"
I read the text of a regular expression into a tree of CELRegexNode. The syntax is the one of RE2 as the package `regexp` of Go reads it: https://github.com/google/re2/wiki/Syntax

```smalltalk
(CELRegexParser new parse: 'a|b*') ""a CELRegexAlternative""
```
"
Class {
	#name : 'CELRegexParser',
	#superclass : 'Object',
	#instVars : [
		'stream',
		'flags',
		'groupNames',
		'depth'
	],
	#category : 'CEL-Regex',
	#package : 'CEL',
	#tag : 'Regex'
}

{ #category : 'parsing' }
CELRegexParser >> add: aNode to: parts [
	"What follows can say how often the node is repeated. It can say it only once."

	| repeated |
	repeated := self parseRepetitionOf: aNode.
	repeated hasInstructions ifTrue: [ parts add: repeated simplest ].
	(repeated ~~ aNode and: [ self peekRepetition ]) ifTrue: [ self signal: 'A repetition cannot be repeated without a group' ]
]

{ #category : 'private' }
CELRegexParser >> addFrom: aCharacter to: anotherCharacter in: aSet [

	(flags includes: $i)
		ifTrue: [ aSet addFoldedFrom: aCharacter to: anotherCharacter ]
		ifFalse: [ aSet addFrom: aCharacter to: anotherCharacter ]
]

{ #category : 'nodes' }
CELRegexParser >> anyCharacter [

	| set |
	set := CELRegexCharacterSet new.
	(flags includes: $s) ifFalse: [ set addCharacter: Character lf ].
	^ set beNegated
]

{ #category : 'parsing - escapes' }
CELRegexParser >> assertionFor: aCharacter [

	aCharacter = $A ifTrue: [ ^ CELRegexAssertion beginOfText ].
	aCharacter = $z ifTrue: [ ^ CELRegexAssertion endOfText ].
	aCharacter = $b ifTrue: [ ^ CELRegexAssertion wordBoundary ].
	aCharacter = $B ifTrue: [ ^ CELRegexAssertion noWordBoundary ].
	^ nil
]

{ #category : 'private' }
CELRegexParser >> foldedSet: aSet [

	| set |
	set := CELRegexCharacterSet new.
	set addAll: aSet.
	(flags includes: $i) ifTrue: [ set addFolded: [ :code | aSet includes: code ] ].
	^ set
]

{ #category : 'accessing' }
CELRegexParser >> groupNames [
	"The names of the groups in their order. A group without a name has nil."

	^ groupNames
]

{ #category : 'nodes' }
CELRegexParser >> lineBegin [

	^ (flags includes: $m)
		  ifTrue: [ CELRegexAssertion beginOfLine ]
		  ifFalse: [ CELRegexAssertion beginOfText ]
]

{ #category : 'nodes' }
CELRegexParser >> lineEnd [

	^ (flags includes: $m)
		  ifTrue: [ CELRegexAssertion endOfLine ]
		  ifFalse: [ CELRegexAssertion endOfText ]
]

{ #category : 'nodes' }
CELRegexParser >> nodeFor: aSet [

	^ CELRegexCharacters new
		  set: aSet;
		  yourself
]

{ #category : 'nodes' }
CELRegexParser >> nodeForCharacter: aCharacter [

	| set |
	set := CELRegexCharacterSet new.
	self addFrom: aCharacter to: aCharacter in: set.
	^ self nodeFor: set
]

{ #category : 'parsing' }
CELRegexParser >> parse: aString [

	| node |
	stream := aString readStream.
	flags := ''.
	groupNames := OrderedCollection new.
	depth := 0.
	node := self parseAlternative.
	stream atEnd ifFalse: [ self signal: 'A ")" closes nothing' ].
	^ node
]

{ #category : 'parsing' }
CELRegexParser >> parseAlternative [

	| parts |
	(depth := depth + 1) > 250 ifTrue: [ self signal: 'The groups are nested too deeply' ].
	parts := OrderedCollection with: self parseSequence.
	[ stream peekFor: $| ] whileTrue: [ parts add: self parseSequence ].
	depth := depth - 1.
	parts size = 1 ifTrue: [ ^ parts first ].
	^ CELRegexAlternative new
		  parts: parts asArray;
		  yourself
]

{ #category : 'parsing - escapes' }
CELRegexParser >> parseCategory [

	| name isNegated set |
	name := (stream peekFor: ${)
		        ifTrue: [ stream upTo: $} ]
		        ifFalse: [ (stream next: 1) asString ].
	isNegated := name beginsWith: '^'.
	isNegated ifTrue: [ name := name allButFirst ].
	set := CELRegexCharacterSet new.
	name = 'Any'
		ifTrue: [ set addTest: [ :code | true ] ]
		ifFalse: [
				(set addCategory: name ignoringCase: (flags includes: $i)) ifFalse: [
					self signal: ('There is no category "{1}" of Unicode' format: { name }) ] ].
	isNegated ifTrue: [ set beNegated ].
	^ set
]

{ #category : 'parsing - escapes' }
CELRegexParser >> parseCharacterEscape [
	"The backslash was read. Answer the character."

	| character |
	stream atEnd ifTrue: [ self signal: 'There is nothing after the last "\"' ].
	character := stream next.
	(character between: $0 and: $7) ifTrue: [ ^ self parseOctalFrom: character ].
	character = $x ifTrue: [ ^ self parseHexadecimal ].
	('aftnrv' includes: character) ifTrue: [ ^ Character value: (#( 7 12 9 10 13 11 ) at: ('aftnrv' indexOf: character)) ].
	(character asInteger < 128 and: [ character isAlphaNumeric not ]) ifTrue: [ ^ character ].
	^ self signal: ('"{1}" means nothing in a regular expression' format: { ('\' , character asString) })
]

{ #category : 'parsing - escapes' }
CELRegexParser >> parseClassEscape [
	"Read `d`, `pL`, `p{Lu}` and the like. Answer their set, or nil."

	| character set |
	character := stream peek.
	('dDsSwWpP' includes: character) ifFalse: [ ^ nil ].
	stream next.
	set := character asLowercase = $p
		       ifTrue: [ self parseCategory ]
		       ifFalse: [
				       self foldedSet: (character asLowercase = $s
						        ifTrue: [ CELRegexCharacterSet spaces ]
						        ifFalse: [
								        CELRegexCharacterSet named: (character asLowercase = $d
										         ifTrue: [ 'digit' ]
										         ifFalse: [ 'word' ]) ]) ].
	character isUppercase ifTrue: [ set beNegated ].
	^ set
]

{ #category : 'parsing - escapes' }
CELRegexParser >> parseEscapeInto: parts [

	| character |
	stream atEnd ifTrue: [ self signal: 'There is nothing after the last "\"' ].
	character := stream peek.
	character = $Q ifTrue: [
			stream next.
			^ self parseQuotedInto: parts ].
	(self assertionFor: character) ifNotNil: [ :assertion |
			stream next.
			^ self add: assertion to: parts ].
	self parseClassEscape ifNotNil: [ :set | ^ self add: (self nodeFor: set) to: parts ].
	self add: (self nodeForCharacter: self parseCharacterEscape) to: parts
]

{ #category : 'parsing - groups' }
CELRegexParser >> parseFlags [
	"Read `i)`, `i-s:` and the like, after the question mark. Answer whether a group begins, which is what the colon says."

	| isOff wasRead |
	isOff := false.
	wasRead := false.
	[ stream atEnd ] whileFalse: [
			| character |
			character := stream next.
			(':)' includes: character) ifTrue: [
					(isOff and: [ wasRead not ]) ifTrue: [ self signalFlags ].
					^ character = $: ].
			character = $-
				ifTrue: [
						isOff ifTrue: [ self signalFlags ].
						isOff := true.
						wasRead := false ]
				ifFalse: [
						('imsU' includes: character) ifFalse: [ self signalFlags ].
						wasRead := true.
						flags := flags copyWithout: character.
						isOff ifFalse: [ flags := flags copyWith: character ] ] ].
	self signalFlags
]

{ #category : 'parsing - groups' }
CELRegexParser >> parseGroupBody [

	| part |
	part := self parseAlternative.
	(stream peekFor: $)) ifFalse: [ self signal: 'A "(" is not closed' ].
	^ part
]

{ #category : 'parsing - groups' }
CELRegexParser >> parseGroupInto: parts [

	| outerFlags part name number |
	outerFlags := flags.
	name := nil.
	(stream peekFor: $?) ifTrue: [
			self parseGroupName ifNotNil: [ :found | name := found ] ifNil: [
					self parseFlags ifFalse: [ ^ self ].
					part := self parseGroupBody.
					flags := outerFlags.
					^ self add: part to: parts ] ].
	groupNames add: name.
	number := groupNames size.
	part := self parseGroupBody.
	flags := outerFlags.
	self
		add: (CELRegexGroup new
				 part: part;
				 number: number;
				 yourself)
		to: parts
]

{ #category : 'parsing - groups' }
CELRegexParser >> parseGroupName [
	"Read `P<name>` or `<name>`. Answer nil if there is no name."

	| position name |
	position := stream position.
	stream peekFor: $P.
	(stream peekFor: $<) ifFalse: [
			stream position: position.
			^ nil ].
	name := self readWhile: [ :each | each asInteger < 128 and: [ each isAlphaNumeric or: [ each = $_ ] ] ].
	(name isNotEmpty and: [ stream peekFor: $> ]) ifFalse: [ self signal: 'The name of a group has letters, digits and "_" only' ].
	^ name
]

{ #category : 'parsing - escapes' }
CELRegexParser >> parseHexadecimal [

	| isBraced digits code |
	isBraced := stream peekFor: ${.
	digits := isBraced
		          ifTrue: [ stream upTo: $} ]
		          ifFalse: [ stream next: 2 ].
	(digits isNotEmpty and: [
		 (isBraced or: [ digits size = 2 ]) and: [ digits allSatisfy: [ :each | '0123456789abcdefABCDEF' includes: each ] ] ]) ifFalse: [
		self signal: '"\x" needs two hexadecimal digits, or some between braces' ].
	code := Integer readFrom: digits asUppercase base: 16.
	code > 16r10FFFF ifTrue: [ self signal: 'There is no such character' ].
	^ Character value: code
]

{ #category : 'parsing' }
CELRegexParser >> parseInteger [

	| digits |
	digits := self readWhile: [ :each | each between: $0 and: $9 ].
	^ digits ifNotEmpty: [ digits asInteger ] ifEmpty: [ nil ]
]

{ #category : 'parsing - sets' }
CELRegexParser >> parseNamedSet [
	"Read `[:alpha:]` or `[:^alpha:]`. Answer nil if there is something else."

	| position name isNegated named set |
	position := stream position.
	((stream peekFor: $[) and: [ stream peekFor: $: ]) ifFalse: [
			stream position: position.
			^ nil ].
	isNegated := stream peekFor: $^.
	name := self readWhile: [ :each | each isLetter ].
	((stream peekFor: $:) and: [ stream peekFor: $] ]) ifFalse: [
			stream position: position.
			^ nil ].
	named := (CELRegexCharacterSet named: name) ifNil: [ self signal: ('There is no set with the name "{1}"' format: { name }) ].
	set := self foldedSet: named.
	isNegated ifTrue: [ set beNegated ].
	^ set
]

{ #category : 'parsing - escapes' }
CELRegexParser >> parseOctalFrom: aDigit [
	"A number that does not begin with 0 has two digits at least, else it would refer to a group."

	| digits |
	digits := String with: aDigit.
	[ digits size < 3 and: [ stream atEnd not and: [ stream peek between: $0 and: $7 ] ] ] whileTrue: [
		digits := digits copyWith: stream next ].
	(aDigit ~= $0 and: [ digits size = 1 ]) ifTrue: [ self signal: 'A pattern cannot refer to a group' ].
	^ Character value: (Integer readFrom: digits base: 8)
]

{ #category : 'parsing' }
CELRegexParser >> parsePartInto: parts [

	| character |
	character := stream next.
	character = $( ifTrue: [ ^ self parseGroupInto: parts ].
	('*+?' includes: character) ifTrue: [ self signal: ('There is nothing before "{1}"' format: { character asString }) ].
	character = ${ ifTrue: [ self parseRange ifNotNil: [ self signal: 'There is nothing before "{"' ] ].
	character = $^ ifTrue: [ ^ self add: self lineBegin to: parts ].
	character = $$ ifTrue: [ ^ self add: self lineEnd to: parts ].
	character = $. ifTrue: [ ^ self add: (self nodeFor: self anyCharacter) to: parts ].
	character = $[ ifTrue: [ ^ self add: (self nodeFor: self parseSet) to: parts ].
	character = $\ ifTrue: [ ^ self parseEscapeInto: parts ].
	self add: (self nodeForCharacter: character) to: parts
]

{ #category : 'parsing - escapes' }
CELRegexParser >> parseQuotedInto: parts [
	"Everything until `\E` stands for itself. A repetition after it is for the last character."

	| text |
	text := stream upToAll: '\E'.
	text ifEmpty: [ ^ self ].
	text allButLastDo: [ :each | parts add: (self nodeForCharacter: each) ].
	self add: (self nodeForCharacter: text last) to: parts
]

{ #category : 'parsing' }
CELRegexParser >> parseRange [
	"The brace was read. Answer nil and stay there if it begins no range."

	| position minimum maximum |
	position := stream position.
	minimum := self parseInteger.
	maximum := minimum.
	(minimum isNotNil and: [ stream peekFor: $, ]) ifTrue: [ maximum := self parseInteger ].
	(minimum isNotNil and: [ stream peekFor: $} ]) ifFalse: [
			stream position: position.
			^ nil ].
	(minimum > 1000 or: [ maximum isNotNil and: [ maximum > 1000 ] ]) ifTrue: [
		self signal: 'A part can be repeated 1000 times at most' ].
	(maximum isNotNil and: [ maximum < minimum ]) ifTrue: [ self signal: 'The range of a repetition is empty' ].
	^ {
		  minimum.
		  maximum }
]

{ #category : 'parsing - sets' }
CELRegexParser >> parseRangeEnd [
	"Answer nil if no range follows. A hyphen just before the end of the set is a character like others."

	(stream peekFor: $-) ifFalse: [ ^ nil ].
	(stream atEnd or: [ stream peek = $] ]) ifTrue: [
			stream skip: -1.
			^ nil ].
	^ self parseSetCharacter
]

{ #category : 'parsing' }
CELRegexParser >> parseRepetitionOf: aNode [

	| range isGreedy |
	range := self parseRepetitionRange ifNil: [ ^ aNode ].
	isGreedy := (stream peekFor: $?) not.
	(flags includes: $U) ifTrue: [ isGreedy := isGreedy not ].
	^ CELRegexRepetition new
		  part: aNode;
		  minimum: range first;
		  maximum: range last;
		  isGreedy: isGreedy;
		  yourself
]

{ #category : 'parsing' }
CELRegexParser >> parseRepetitionRange [
	"Answer the least and the greatest number of times, or nil. A brace that begins no range is a character like others."

	| position |
	(stream peekFor: $*) ifTrue: [ ^ #( 0 nil ) ].
	(stream peekFor: $+) ifTrue: [ ^ #( 1 nil ) ].
	(stream peekFor: $?) ifTrue: [ ^ #( 0 1 ) ].
	position := stream position.
	(stream peekFor: ${) ifFalse: [ ^ nil ].
	^ self parseRange ifNil: [
			  stream position: position.
			  nil ]
]

{ #category : 'parsing' }
CELRegexParser >> parseSequence [

	| parts |
	parts := OrderedCollection new.
	[ stream atEnd or: [ stream peek = $| or: [ stream peek = $) ] ] ] whileFalse: [ self parsePartInto: parts ].
	^ CELRegexSequence new
		  parts: parts asArray;
		  yourself
]

{ #category : 'parsing - sets' }
CELRegexParser >> parseSet [
	"The `[` was read. A `]` that comes first is a character like others."

	| set isNegated isFirst |
	set := CELRegexCharacterSet new.
	isNegated := stream peekFor: $^.
	isFirst := true.
	[
		stream atEnd ifTrue: [ self signal: 'A "[" is not closed' ].
		isFirst not and: [ stream peekFor: $] ] ] whileFalse: [
			isFirst := false.
			self parseSetPartInto: set ].
	isNegated ifTrue: [ set beNegated ].
	^ set
]

{ #category : 'parsing - sets' }
CELRegexParser >> parseSetCharacter [

	stream atEnd ifTrue: [ self signal: 'A "[" is not closed' ].
	^ (stream peekFor: $\)
		  ifTrue: [ self parseCharacterEscape ]
		  ifFalse: [ stream next ]
]

{ #category : 'parsing - sets' }
CELRegexParser >> parseSetPartInto: aSet [

	| first last |
	self parseNamedSet ifNotNil: [ :set | ^ aSet addAll: set ].
	(stream peekFor: $\) ifTrue: [
			stream atEnd ifFalse: [ self parseClassEscape ifNotNil: [ :set | ^ aSet addAll: set ] ].
			stream skip: -1 ].
	first := self parseSetCharacter.
	last := self parseRangeEnd ifNil: [ first ].
	last < first ifTrue: [
			self signal: ('The range "{1}-{2}" is empty' format: {
						 first asString.
						 last asString }) ].
	self addFrom: first to: last in: aSet
]

{ #category : 'parsing' }
CELRegexParser >> peekRepetition [

	| position isRepetition |
	stream atEnd ifTrue: [ ^ false ].
	('*+?' includes: stream peek) ifTrue: [ ^ true ].
	position := stream position.
	isRepetition := (stream peekFor: ${) and: [ self parseRange isNotNil ].
	stream position: position.
	^ isRepetition
]

{ #category : 'private' }
CELRegexParser >> readWhile: aBlock [

	^ String streamContents: [ :out |
		  [ stream atEnd not and: [ aBlock value: stream peek ] ] whileTrue: [ out nextPut: stream next ] ]
]

{ #category : 'private' }
CELRegexParser >> signal: aString [

	^ CELRegexError signal: aString
]

{ #category : 'parsing - groups' }
CELRegexParser >> signalFlags [

	self signal: 'After "(?" only the options i, m, s and U can come, or the name of a group'
]
