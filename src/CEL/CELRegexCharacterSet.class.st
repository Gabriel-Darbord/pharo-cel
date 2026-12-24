"
I am a set of characters, such as `[a-z\d]`. I have ranges of code points, and tests for what has no short list of ranges.

```smalltalk
(CELRegexCharacterSet new addFrom: $a to: $z; yourself) includes: $b codePoint ""true""
```
"
Class {
	#name : 'CELRegexCharacterSet',
	#superclass : 'Object',
	#instVars : [
		'tests',
		'isNegated',
		'ascii'
	],
	#classInstVars : [
		'namedSets'
	],
	#category : 'CEL-Regex',
	#package : 'CEL',
	#tag : 'Regex'
}

{ #category : 'accessing' }
CELRegexCharacterSet class >> categories [

	^ #( 'Cc' 'Cf' 'Co' 'Cs' 'Ll' 'Lm' 'Lo' 'Lt' 'Lu' 'Mc' 'Me' 'Mn' 'Nd' 'Nl' 'No' 'Pc' 'Pd' 'Pe' 'Pf' 'Pi' 'Po' 'Ps' 'Sc' 'Sk' 'Sm'
	     'So' 'Zl' 'Zp' 'Zs' )
]

{ #category : 'accessing' }
CELRegexCharacterSet class >> named: aName [
	"Answer the set of ASCII characters that `[[:name:]]` stands for, or nil."

	^ self namedSets at: aName ifAbsent: [ nil ]
]

{ #category : 'accessing' }
CELRegexCharacterSet class >> namedSets [

	^ namedSets ifNil: [
			  namedSets := {
				               ('alnum' -> '09AZaz').
				               ('alpha' -> 'AZaz').
				               ('ascii' -> (String with: Character null with: Character delete)).
				               ('blank' -> (String
					                 with: Character tab
					                 with: Character tab
					                 with: Character space
					                 with: Character space)).
				               ('cntrl' -> (String
					                 with: Character null
					                 with: (Character value: 31)
					                 with: Character delete
					                 with: Character delete)).
				               ('digit' -> '09').
				               ('graph' -> '!~').
				               ('lower' -> 'az').
				               ('print' -> ' ~').
				               ('punct' -> '!/:@[`{~').
				               ('space' -> (String
					                 with: Character tab
					                 with: Character cr
					                 with: Character space
					                 with: Character space)).
				               ('upper' -> 'AZ').
				               ('word' -> '09AZaz__').
				               ('xdigit' -> '09AFaf') } asDictionary collect: [ :ranges | self ranges: ranges ] ]
]

{ #category : 'instance creation' }
CELRegexCharacterSet class >> ranges: aString [
	"Each pair of characters is a range."

	| set |
	set := self new.
	aString pairsDo: [ :first :last | set addFrom: first to: last ].
	^ set
]

{ #category : 'accessing' }
CELRegexCharacterSet class >> spaces [
	"What `\s` stands for. The vertical tab is not in it, as in RE2."

	^ self ranges: (String
			   with: Character tab
			   with: Character lf
			   with: Character newPage
			   with: Character cr
			   with: Character space
			   with: Character space)
]

{ #category : 'adding' }
CELRegexCharacterSet >> addAll: aSet [

	self addTest: [ :code | aSet includes: code ]
]

{ #category : 'adding' }
CELRegexCharacterSet >> addCategory: aName ignoringCase: aBoolean [
	"The name is a category of Unicode such as `L` or `Lu`. Answer whether there is one."

	| numbers table test |
	numbers := self class categories select: [ :name | name beginsWith: aName ] thenCollect: [ :name | Unicode classVarNamed: name ].
	(aName isEmpty or: [ numbers isEmpty ]) ifTrue: [ ^ false ].
	table := Unicode generalCategory.
	test := [ :code | code < table size and: [ numbers includes: (table at: code + 1) ] ].
	self addTest: test.
	aBoolean ifTrue: [ self addFolded: test ].
	^ true
]

{ #category : 'adding' }
CELRegexCharacterSet >> addCharacter: aCharacter [

	self addFrom: aCharacter to: aCharacter
]

{ #category : 'adding' }
CELRegexCharacterSet >> addFolded: aBlock [
	"Add the characters of which another case is in the block."

	self addTest: [ :code |
			| character |
			character := Character value: code.
			(aBlock value: character asLowercase asInteger) or: [ aBlock value: character asUppercase asInteger ] ]
]

{ #category : 'adding' }
CELRegexCharacterSet >> addFoldedFrom: aCharacter to: anotherCharacter [
	"Add the characters, and those that differ from them only by their case."

	self addFrom: aCharacter to: anotherCharacter.
	self addFolded: tests last.
	anotherCharacter asInteger - aCharacter asInteger < 200 ifTrue: [
			aCharacter asInteger to: anotherCharacter asInteger do: [ :code |
					| character |
					character := Character value: code.
					character isLetter ifTrue: [
							self
								addCharacter: character asLowercase;
								addCharacter: character asUppercase ] ] ]
]

{ #category : 'adding' }
CELRegexCharacterSet >> addFrom: aCharacter to: anotherCharacter [

	| first last |
	first := aCharacter asInteger.
	last := anotherCharacter asInteger.
	self addTest: [ :code | code between: first and: last ]
]

{ #category : 'adding' }
CELRegexCharacterSet >> addTest: aBlock [
	"The block gets a code point."

	tests add: aBlock.
	ascii := nil
]

{ #category : 'private' }
CELRegexCharacterSet >> ascii [
	"What I answer for the characters that are used most."

	^ ascii ifNil: [ ascii := (0 to: 127) asArray collect: [ :each | self computeIncludes: each ] ]
]

{ #category : 'adding' }
CELRegexCharacterSet >> beNegated [

	isNegated := isNegated not.
	ascii := nil
]

{ #category : 'private' }
CELRegexCharacterSet >> computeIncludes: aCodePoint [

	^ (tests anySatisfy: [ :test | test value: aCodePoint ]) ~= isNegated
]

{ #category : 'testing' }
CELRegexCharacterSet >> includes: aCodePoint [

	^ aCodePoint < 128
		  ifTrue: [ self ascii at: aCodePoint + 1 ]
		  ifFalse: [ self computeIncludes: aCodePoint ]
]

{ #category : 'initialization' }
CELRegexCharacterSet >> initialize [

	super initialize.
	tests := OrderedCollection new.
	isNegated := false
]
