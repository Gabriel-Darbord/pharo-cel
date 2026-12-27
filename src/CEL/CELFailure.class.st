"
I am an error of a rule. While the rule runs, I travel through it like a value.

```smalltalk
(CELEnvironment new compile: '1 / 0') resultWith: Dictionary new. ""a CELFailure(divisionByZero at 3: Division by zero)""
```

My kind is a symbol that a program can test. My position is the place in the text of the rule. When a method or a block of the program failed, my cause is its error.
"
Class {
	#name : 'CELFailure',
	#superclass : 'CELNoValue',
	#instVars : [
		'kind',
		'messageText',
		'position',
		'cause'
	],
	#category : 'CEL-Values',
	#package : 'CEL',
	#tag : 'Values'
}

{ #category : 'instance creation' }
CELFailure class >> kind: aSymbol message: aString [

	^ self new setKind: aSymbol message: aString
]

{ #category : 'instance creation' }
CELFailure class >> kind: aSymbol message: aString cause: anException [

	^ (self kind: aSymbol message: aString) setCause: anException
]

{ #category : 'instance creation - kinds' }
CELFailure class >> noField: aName in: aType [

	^ self kind: #noSuchField message: ('The type "{1}" has no field "{2}"' format: {
				   aType runtimeName.
				   aName })
]

{ #category : 'instance creation' }
CELFailure class >> noField: aName inMessage: aMessageName [

	^ self kind: #noSuchField message: ('The message "{1}" has no field "{2}"' format: {
				   aMessageName.
				   aName })
]

{ #category : 'instance creation - kinds' }
CELFailure class >> noFieldsIn: aType [

	^ self kind: #noSuchOverload message: ('The type "{1}" has no fields' format: { aType runtimeName })
]

{ #category : 'instance creation - kinds' }
CELFailure class >> noOverloadOf: aName for: types [

	^ self kind: #noSuchOverload message: ('"{1}" cannot be applied to ({2})' format: {
				   (CELOperatorNode signOf: aName).
				   (', ' join: (types collect: [ :each | each runtimeName ])) })
]

{ #category : 'instance creation - kinds' }
CELFailure class >> noSuchKey [

	^ self kind: #noSuchKey message: 'There is no such key in the map'
]

{ #category : 'instance creation - kinds' }
CELFailure class >> overflow: aType [

	^ self kind: #overflow message: ('The result does not fit in the type "{1}"' format: { aType runtimeName })
]

{ #category : 'instance creation - kinds' }
CELFailure class >> typeOf: aName is: aType not: anExpectedType [

	^ self kind: #typeMismatch message: ('{1} is of type "{2}", but was declared as "{3}"' format: {
				   aName.
				   aType runtimeName.
				   anExpectedType })
]

{ #category : 'instance creation - kinds' }
CELFailure class >> unknownType: aName [
	"A message came whose type the environment does not have."

	^ self kind: #unknownType message: ('The message type "{1}" is not declared' format: { aName })
]

{ #category : 'accessing' }
CELFailure >> atPosition: aPosition [
	"Answer me with a position. A failure keeps the first position it gets, which is where it began."

	^ position ifNil: [ self copy setPosition: aPosition ] ifNotNil: [ self ]
]

{ #category : 'accessing' }
CELFailure >> cause [

	^ cause
]

{ #category : 'writing' }
CELFailure >> celDescribeWith: aDescriber [

	aDescriber write: 'error: ' , messageText
]

{ #category : 'converting' }
CELFailure >> celPharoValue [

	| class |
	class := kind = #limitExceeded
		         ifTrue: [ CELLimitExceeded ]
		         ifFalse: [ CELEvaluationError ].
	^ class new
		  failure: self;
		  signal
]

{ #category : 'testing' }
CELFailure >> isFailure [

	^ true
]

{ #category : 'accessing' }
CELFailure >> kind [

	^ kind
]

{ #category : 'accessing' }
CELFailure >> messageText [

	^ messageText
]

{ #category : 'accessing' }
CELFailure >> position [

	^ position
]

{ #category : 'printing' }
CELFailure >> printOn: aStream [

	super printOn: aStream.
	aStream << '(' << kind.
	position ifNotNil: [ aStream << ' at ' << position asString ].
	aStream << ': ' << messageText << ')'
]

{ #category : 'initialization' }
CELFailure >> setCause: anException [

	cause := anException
]

{ #category : 'initialization' }
CELFailure >> setKind: aSymbol message: aString [

	kind := aSymbol.
	messageText := aString
]

{ #category : 'initialization' }
CELFailure >> setPosition: anInteger [

	position := anInteger
]
