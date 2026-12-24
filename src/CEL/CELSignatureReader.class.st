"
I read the type of a variable or the signature of a function. The syntax is the one that the CEL project chose for its configuration files, with an arrow before the type of the result.

```smalltalk
CELSignatureReader readType: 'map<string,dyn>'. ""map<string,dyn>""
(CELSignatureReader readFunction: 'string.charAt(int) -> string') isMember. ""true""
```

What stands before the last dot of the name decides how the function is called. If it is a type, as in `string.charAt(int)`, the function is called on a value: `name.charAt(0)`. If not, as in `math.greatest(int,int)`, it belongs to the name.
"
Class {
	#name : 'CELSignatureReader',
	#superclass : 'Object',
	#instVars : [
		'stream',
		'types',
		'source'
	],
	#category : 'CEL-Types',
	#package : 'CEL',
	#tag : 'Types'
}

{ #category : 'reading' }
CELSignatureReader class >> readFunction: aString [

	^ self readFunction: aString types: Dictionary new
]

{ #category : 'reading' }
CELSignatureReader class >> readFunction: aString types: aDictionary [
	"Answer an overload that has no implementation yet."

	^ (self new setSource: aString types: aDictionary) readFunction
]

{ #category : 'reading' }
CELSignatureReader class >> readType: aString [

	^ self readType: aString types: Dictionary new
]

{ #category : 'reading' }
CELSignatureReader class >> readType: aString types: aDictionary [
	"The dictionary has the types that I look for beside the standard ones, by name."

	^ (self new setSource: aString types: aDictionary) readWholeType
]

{ #category : 'private' }
CELSignatureReader >> apply: parameters to: aType [
	"Where a type is declared, its parameters are names such as `~T`."

	| expected |
	expected := aType parameters count: [ :type | type isTypeParameter ].
	parameters ifNil: [
			expected = 0 ifTrue: [ ^ aType ].
			self signalCount: expected for: aType ].
	expected = 0 ifTrue: [ self signal: ('"{1}" cannot have type parameters' format: { aType }) ].
	parameters size = expected ifFalse: [ self signalCount: expected for: aType ].
	^ aType withParameters: parameters
]

{ #category : 'private' }
CELSignatureReader >> listOf: parameters [

	parameters ifNil: [ ^ CELType list ].
	parameters size = 1 ifFalse: [ self signal: 'list expects at most 1 parameter' ].
	^ CELType listOf: parameters first
]

{ #category : 'private' }
CELSignatureReader >> mapOf: parameters [

	parameters ifNil: [ ^ CELType map ].
	parameters size = 2 ifFalse: [ self signal: 'map expects 0 or 2 parameters' ].
	^ CELType mapFrom: parameters first to: parameters last
]

{ #category : 'reading' }
CELSignatureReader >> readFunction [

	| head receiver name parameters result |
	head := stream upTo: $(.
	name := head copyAfterLast: $..
	(head isEmpty or: [ head last = $. ]) ifTrue: [ self signalInvalid ].
	receiver := self receiverIn: head.
	parameters := self readTypesUntil: $).
	result := (stream peekFor: $-)
		          ifTrue: [
				          (stream peekFor: $>) ifFalse: [ self signalInvalid ].
				          self readWholeType ]
		          ifFalse: [ CELType dyn ].
	stream atEnd ifFalse: [ self signalInvalid ].
	^ receiver
		  ifNil: [ CELOverload named: head parameters: parameters result: result ]
		  ifNotNil: [ (CELOverload named: name parameters: { receiver } , parameters result: result) beMember ]
]

{ #category : 'reading' }
CELSignatureReader >> readName [

	| name |
	name := String streamContents: [ :aStream |
			        [ stream atEnd not and: [ stream peek isAlphaNumeric or: [ stream peek = $_ or: [ stream peek = $. ] ] ] ] whileTrue: [
				        aStream nextPut: stream next ] ].
	name ifEmpty: [ self signalInvalid ].
	^ name
]

{ #category : 'reading' }
CELSignatureReader >> readType [

	| name parameters |
	(stream peekFor: $~) ifTrue: [ ^ CELType parameter: self readName ].
	name := self readName.
	parameters := (stream peekFor: $<) ifTrue: [ self readTypesUntil: $> ].
	(parameters isNotNil and: [ parameters isEmpty ]) ifTrue: [ self signal: 'empty type parameter list' ].
	name = 'list' ifTrue: [ ^ self listOf: parameters ].
	name = 'map' ifTrue: [ ^ self mapOf: parameters ].
	name = 'type' ifTrue: [ ^ self typeOf: parameters ].
	name = 'optional_type' ifTrue: [ ^ self apply: parameters to: (CELType optionalOf: (CELType parameter: 'T')) ].
	^ self apply: parameters to: (self typeNamed: name ifAbsent: [ self signal: ('undefined type name "{1}"' format: { name }) ])
]

{ #category : 'reading' }
CELSignatureReader >> readTypesUntil: aCharacter [

	| list |
	(stream peekFor: aCharacter) ifTrue: [ ^ #(  ) ].
	list := OrderedCollection with: self readType.
	[ stream peekFor: $, ] whileTrue: [ list add: self readType ].
	(stream peekFor: aCharacter) ifFalse: [ self signalInvalid ].
	^ list asArray
]

{ #category : 'reading' }
CELSignatureReader >> readWholeType [

	| type |
	type := self readType.
	stream atEnd ifFalse: [ self signalInvalid ].
	^ type
]

{ #category : 'private' }
CELSignatureReader >> receiverIn: aString [
	"Answer the type before the last dot of a function's name, or nil if there is none or it is no type."

	| prefix |
	prefix := (aString includes: $.)
		          ifTrue: [ aString copyUpToLast: $. ]
		          ifFalse: [ ^ nil ].
	(prefix includesAny: '<~') ifTrue: [ ^ self class readType: prefix types: types ].
	^ self typeNamed: prefix ifAbsent: [ nil ]
]

{ #category : 'initialization' }
CELSignatureReader >> setSource: aString types: aDictionary [

	source := aString.
	types := aDictionary.
	stream := (aString reject: [ :character | character isSeparator ]) readStream
]

{ #category : 'signalling' }
CELSignatureReader >> signal: aProblem [

	^ CELSignatureError signal: ('{1}, in "{2}"' format: {
				   aProblem.
				   source })
]

{ #category : 'signalling' }
CELSignatureReader >> signalCount: anInteger for: aType [

	self signal: ('{1} expects {2} parameter{3}' format: {
				 aType name.
				 anInteger.
				 (anInteger = 1
					  ifTrue: [ '' ]
					  ifFalse: [ 's' ]) })
]

{ #category : 'signalling' }
CELSignatureReader >> signalInvalid [

	self signal: 'Invalid type signature'
]

{ #category : 'private' }
CELSignatureReader >> typeNamed: aName ifAbsent: aBlock [

	^ types at: aName ifAbsent: [ CELType standardNamed: aName ifAbsent: aBlock ]
]

{ #category : 'private' }
CELSignatureReader >> typeOf: parameters [

	(parameters isNil or: [ parameters = { CELType dyn } ]) ifTrue: [ ^ CELType type ].
	parameters size = 1 ifFalse: [ self signal: 'type expects at most 1 parameter' ].
	^ CELType typeOf: parameters first
]
