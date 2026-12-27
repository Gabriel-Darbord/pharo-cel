"
I cut the text of an expression into tokens. I follow the lexical rules of the CEL specification, with one difference: a comment also ends at a carriage return, because that is how Pharo ends a line.

```smalltalk
| scanner |
scanner := CELScanner on: 'age >= 18'.
scanner next text. ""'age'""
scanner next text. ""'>='""
scanner next value. ""18""
```
"
Class {
	#name : 'CELScanner',
	#superclass : 'Object',
	#instVars : [
		'source',
		'position',
		'start'
	],
	#classVars : [
		'Escapes',
		'Signs'
	],
	#category : 'CEL-Syntax',
	#package : 'CEL',
	#tag : 'Syntax'
}

{ #category : 'accessing - tokens' }
CELScanner class >> escapes [
	"The characters that stand for one other character after a backslash."

	^ Escapes ifNil: [
			  Escapes := Dictionary newFromPairs: {
					             $a.
					             7.
					             $b.
					             8.
					             $t.
					             9.
					             $n.
					             10.
					             $v.
					             11.
					             $f.
					             12.
					             $r.
					             13.
					             $\.
					             $\ codePoint.
					             $?.
					             $? codePoint.
					             $".
					             $" codePoint.
					             $'.
					             $' codePoint.
					             $`.
					             $` codePoint } ]
]

{ #category : 'accessing - tokens' }
CELScanner class >> keywords [
	"The words that can never be a name, not even the name of a field."

	^ #( 'true' 'false' 'null' 'in' )
]

{ #category : 'instance creation' }
CELScanner class >> on: aString [

	^ self new setSource: aString
]

{ #category : 'class initialization' }
CELScanner class >> reset [
	"See CEL class>>#reset."

	Escapes := nil.
	Signs := nil
]

{ #category : 'accessing - tokens' }
CELScanner class >> signs [
	"The longest signs come first, so that `<=` is not read as `<`."

	^ Signs ifNil: [
		  Signs := #( '&&' '||' '==' '!=' '<=' '>=' '<' '>' '!' '+' '-' '*' '/' '%' '?' ':' '.' ',' '(' ')' '[' ']' '{' '}' ) ]
]

{ #category : 'private - numbers' }
CELScanner >> integerFrom: digits base: anInteger [
	"Reading takes a time that grows with the square of the length. No number of more than 20 digits fits in 64 bits, so I answer a large one without reading it."

	| significant |
	significant := digits trimLeft: [ :digit | digit = $0 ].
	significant ifEmpty: [ ^ 0 ].
	significant size > 20 ifTrue: [ ^ 1 bitShift: 80 ].
	^ Integer readFrom: significant asUppercase base: anInteger
]

{ #category : 'private - numbers' }
CELScanner >> integerToken: anInteger [

	(self peek == $u or: [ self peek == $U ]) ifFalse: [ ^ self token: #integer value: anInteger ].
	position := position + 1.
	^ self token: #unsigned value: anInteger
]

{ #category : 'private - scanning' }
CELScanner >> isAt: aSign [

	^ aSign first == self peek and: [ aSign size = 1 or: [ aSign second == (self peekAt: 1) ] ]
]

{ #category : 'private - texts' }
CELScanner >> isAtEndOf: quote long: isLong [

	| character |
	character := self peek ifNil: [
			             self signal: 'The text that starts here has no end' at: start expected: (String
					              new: (isLong
							               ifTrue: [ 3 ]
							               ifFalse: [ 1 ])
					              withAll: quote) ].
	isLong ifTrue: [ ^ character == quote and: [ (self peekAt: 1) == quote and: [ (self peekAt: 2) == quote ] ] ].
	(character == Character lf or: [ character == Character cr ]) ifTrue: [
		self signal: 'A text between single quotes marks ends on its own line' at: position expected: quote asString ].
	^ character == quote
]

{ #category : 'private - numbers' }
CELScanner >> isAtExponent [

	| next |
	(self peek == $e or: [ self peek == $E ]) ifFalse: [ ^ false ].
	next := self peekAt: 1.
	(next == $+ or: [ next == $- ]) ifTrue: [ next := self peekAt: 2 ].
	^ self isDigit: next
]

{ #category : 'private - numbers' }
CELScanner >> isAtFraction [

	^ self peek == $. and: [ self isDigit: (self peekAt: 1) ]
]

{ #category : 'private - characters' }
CELScanner >> isDigit: aCharacter [

	^ aCharacter isNotNil and: [ aCharacter between: $0 and: $9 ]
]

{ #category : 'private - characters' }
CELScanner >> isHexDigit: aCharacter [

	^ (self isDigit: aCharacter) or: [
		  aCharacter isNotNil and: [ (aCharacter between: $a and: $f) or: [ aCharacter between: $A and: $F ] ] ]
]

{ #category : 'private - characters' }
CELScanner >> isNamePart: aCharacter [

	^ (self isNameStart: aCharacter) or: [ self isDigit: aCharacter ]
]

{ #category : 'private - characters' }
CELScanner >> isNameStart: aCharacter [

	^ aCharacter isNotNil and: [ (aCharacter between: $a and: $z) or: [ (aCharacter between: $A and: $Z) or: [ aCharacter == $_ ] ] ]
]

{ #category : 'scanning' }
CELScanner >> next [
	"Answer the next token. At the end of the text, answer a token of the kind #end, again and again."

	| character |
	self skipBlanks.
	start := position.
	character := self peek ifNil: [
			             ^ CELToken
				               kind: #end
				               text: ''
				               value: nil
				               start: start ].
	(self isNameStart: character) ifTrue: [ ^ self scanNameOrText ].
	(self isDigit: character) ifTrue: [ ^ self scanNumber ].
	(character == $. and: [ self isDigit: (self peekAt: 1) ]) ifTrue: [ ^ self scanDouble ].
	(character == $" or: [ character == $' ]) ifTrue: [ ^ self scanTextRaw: false bytes: false ].
	character == $` ifTrue: [ ^ self scanQuotedName ].
	^ self scanSign
]

{ #category : 'private - characters' }
CELScanner >> peek [

	^ self peekAt: 0
]

{ #category : 'private - characters' }
CELScanner >> peekAt: anInteger [
	"Answer the character so many places further, or nil after the end."

	| index |
	index := position + anInteger.
	^ index <= source size ifTrue: [ source at: index ]
]

{ #category : 'private - texts' }
CELScanner >> scanCodeAfter: anOffset digits: aSize base: aBase [

	| code |
	code := 0.
	anOffset to: anOffset + aSize - 1 do: [ :index |
			| digit |
			digit := (self isHexDigit: (self peekAt: index))
				         ifTrue: [ (self peekAt: index) asUppercase digitValue ]
				         ifFalse: [ aBase ].
			digit < aBase ifFalse: [
				self signal: 'The escape needs ' , aSize asString , ' digits' at: position expected: 'a digit of base ' , aBase asString ].
			code := code * aBase + digit ].
	position := position + anOffset + aSize.
	^ code
]

{ #category : 'private - texts' }
CELScanner >> scanCodePointOf: aSize into: target [

	| escape code |
	escape := position.
	code := self scanCodeAfter: 2 digits: aSize base: 16.
	(code > 16r10FFFF or: [ code between: 16rD800 and: 16rDFFF ]) ifTrue: [
		self signal: 'This number is not a character of Unicode' at: escape ].
	(target addCodePoint: code) ifFalse: [ self signal: 'Bytes have no escape for a character of Unicode' at: escape ]
]

{ #category : 'private - numbers' }
CELScanner >> scanDouble [

	| value |
	self isAtFraction ifTrue: [
			position := position + 1.
			self skipDigits ].
	self isAtExponent ifTrue: [
			position := position + 2.
			self skipDigits ].
	value := CELDoubleFormat read: (source copyFrom: start to: position - 1).
	value isInfinite ifTrue: [ self signal: 'The number is too large for a double' at: start ].
	^ self token: #literal value: value
]

{ #category : 'private - texts' }
CELScanner >> scanEscapeInto: target [

	| character |
	character := self peekAt: 1.
	self class escapes at: character ifPresent: [ :code |
			position := position + 2.
			^ target addCharacter: (Character value: code) ].
	(character == $x or: [ character == $X ]) ifTrue: [ ^ target addByte: (self scanCodeAfter: 2 digits: 2 base: 16) ].
	(character isNotNil and: [ character between: $0 and: $3 ]) ifTrue: [
		^ target addByte: (self scanCodeAfter: 1 digits: 3 base: 8) ].
	character == $u ifTrue: [ ^ self scanCodePointOf: 4 into: target ].
	character == $U ifTrue: [ ^ self scanCodePointOf: 8 into: target ].
	self
		signal: 'There is no such escape in a text'
		at: position
		expected: 'one of \a \b \f \n \r \t \v \\ \? \" \'' \` \x \u \U or an octal number'
]

{ #category : 'private - numbers' }
CELScanner >> scanHexadecimal [

	position := position + 2.
	[ self isHexDigit: self peek ] whileTrue: [ position := position + 1 ].
	^ self integerToken: (self integerFrom: (source copyFrom: start + 2 to: position - 1) base: 16)
]

{ #category : 'private - scanning' }
CELScanner >> scanNameOrText [
	"A string can start with the letters r and b, which look like a name until the quote."

	| name |
	[ self isNamePart: self peek ] whileTrue: [ position := position + 1 ].
	name := source copyFrom: start to: position - 1.
	(self peek == $" or: [ self peek == $' ]) ifTrue: [
			name asLowercase = 'r' ifTrue: [ ^ self scanTextRaw: true bytes: false ].
			name asLowercase = 'b' ifTrue: [ ^ self scanTextRaw: false bytes: true ].
			name asLowercase = 'br' ifTrue: [ ^ self scanTextRaw: true bytes: true ] ].
	^ self
		  token: ((self class keywords includes: name)
				   ifTrue: [ #operator ]
				   ifFalse: [ #identifier ])
		  value: name
]

{ #category : 'private - numbers' }
CELScanner >> scanNumber [

	(self peek == $0 and: [ (self peekAt: 1) == $x and: [ self isHexDigit: (self peekAt: 2) ] ]) ifTrue: [ ^ self scanHexadecimal ].
	self skipDigits.
	(self isAtFraction or: [ self isAtExponent ]) ifTrue: [ ^ self scanDouble ].
	^ self integerToken: (self integerFrom: (source copyFrom: start to: position - 1) base: 10)
]

{ #category : 'private - scanning' }
CELScanner >> scanQuotedName [

	| name |
	position := position + 1.
	[ (self isNamePart: self peek) or: [ self peek isNotNil and: [ './- ' includes: self peek ] ] ] whileTrue: [
		position := position + 1 ].
	self peek == $` ifFalse: [
		self
			signal: 'A name between backticks has only letters, digits, spaces and the signs _ . / -'
			at: position
			expected: 'a backtick' ].
	name := source copyFrom: start + 1 to: position - 1.
	name ifEmpty: [ self signal: 'There is no name between the backticks' at: position expected: 'a name' ].
	position := position + 1.
	^ self token: #quotedIdentifier value: name
]

{ #category : 'private - scanning' }
CELScanner >> scanSign [

	self class signs do: [ :sign |
			(self isAt: sign) ifTrue: [
					position := position + sign size.
					^ self token: #operator value: nil ] ].
	position := position + 1.
	self signal: 'The character "' , (source at: start) asString , '" has no meaning here' at: start
]

{ #category : 'private - texts' }
CELScanner >> scanTextRaw: isRaw bytes: isBytes [
	"I stand at the first quote. Three of them open a text that can have several lines."

	| quote isLong quotes target |
	quote := self peek.
	isLong := (self peekAt: 1) == quote and: [ (self peekAt: 2) == quote ].
	quotes := isLong
		          ifTrue: [ 3 ]
		          ifFalse: [ 1 ].
	position := position + quotes.
	target := (isBytes
		           ifTrue: [ CELBytesBuilder ]
		           ifFalse: [ CELStringBuilder ]) new.
	[ self isAtEndOf: quote long: isLong ] whileFalse: [
			(self peek == $\ and: [ isRaw not ])
				ifTrue: [ self scanEscapeInto: target ]
				ifFalse: [
						target addCharacter: self peek.
						position := position + 1 ] ].
	position := position + quotes.
	^ self token: #literal value: target contents
]

{ #category : 'initialization' }
CELScanner >> setSource: aString [

	source := aString.
	position := 1
]

{ #category : 'signalling' }
CELScanner >> signal: aProblem at: anInteger [

	^ self signal: aProblem at: anInteger expected: nil
]

{ #category : 'signalling' }
CELScanner >> signal: aProblem at: anInteger expected: anExpectation [

	^ CELSyntaxError
		  signalIn: source
		  at: anInteger
		  problem: aProblem
		  expected: anExpectation
]

{ #category : 'private - scanning' }
CELScanner >> skipBlanks [

	| character |
	[ (character := self peek) isNotNil ] whileTrue: [
			(#( 9 10 12 13 32 ) includes: character codePoint)
				ifTrue: [ position := position + 1 ]
				ifFalse: [
						(character == $/ and: [ (self peekAt: 1) == $/ ]) ifFalse: [ ^ self ].
						self skipLine ] ]
]

{ #category : 'private - scanning' }
CELScanner >> skipDigits [

	[ self isDigit: self peek ] whileTrue: [ position := position + 1 ]
]

{ #category : 'private - scanning' }
CELScanner >> skipLine [

	[ self peek isNil or: [ self peek == Character lf or: [ self peek == Character cr ] ] ] whileFalse: [ position := position + 1 ]
]

{ #category : 'accessing' }
CELScanner >> source [

	^ source
]

{ #category : 'private - scanning' }
CELScanner >> token: aSymbol value: anObject [

	^ CELToken
		  kind: aSymbol
		  text: (source copyFrom: start to: position - 1)
		  value: anObject
		  start: start
]
