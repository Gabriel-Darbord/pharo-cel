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
		'ascii',
		'latest'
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

{ #category : 'class initialization' }
CELRegexCharacterSet class >> reset [
	"See CEL class>>#reset."

	namedSets := nil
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

	self addTest: [ :code | (CELRegexCaseFolding othersOf: code) anySatisfy: aBlock ]
]

{ #category : 'adding' }
CELRegexCharacterSet >> addFoldedFrom: aCharacter to: anotherCharacter [
	"Add the characters, and those that differ from them only by their case."

	self addFrom: aCharacter to: anotherCharacter.
	self addFolded: tests last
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
	self forgetAnswers
]

{ #category : 'private' }
CELRegexCharacterSet >> ascii [
	"What I answered for the characters that are used most, or nil where nobody asked. Most sets are asked for a few characters only."

	^ ascii ifNil: [ ascii := Array new: 128 ]
]

{ #category : 'adding' }
CELRegexCharacterSet >> beNegated [

	isNegated := isNegated not.
	self forgetAnswers
]

{ #category : 'private' }
CELRegexCharacterSet >> computeIncludes: aCodePoint [

	^ (tests anySatisfy: [ :test | test value: aCodePoint ]) ~= isNegated
]

{ #category : 'private' }
CELRegexCharacterSet >> forgetAnswers [

	ascii := nil.
	latest := nil
]

{ #category : 'testing' }
CELRegexCharacterSet >> includes: aCodePoint [

	| known |
	aCodePoint < 128 ifFalse: [ ^ self includesLetter: aCodePoint ].
	known := self ascii.
	^ (known at: aCodePoint + 1) ifNil: [ known at: aCodePoint + 1 put: (self computeIncludes: aCodePoint) ]
]

{ #category : 'private' }
CELRegexCharacterSet >> includesLetter: aCodePoint [
	"In a pattern such as `[a-z]{900}`, hundreds of instructions ask me for the same character, one after the other. So I remember the last answer. It is one object, because another process can ask me at the same time."

	| answer |
	answer := latest.
	(answer isNil or: [ answer key ~= aCodePoint ]) ifTrue: [ latest := answer := aCodePoint -> (self computeIncludes: aCodePoint) ].
	^ answer value
]

{ #category : 'initialization' }
CELRegexCharacterSet >> initialize [

	super initialize.
	tests := OrderedCollection new.
	isNegated := false
]
