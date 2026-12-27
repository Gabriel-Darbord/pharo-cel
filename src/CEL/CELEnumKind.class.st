"
I am an enumeration of Protobuf. A rule sees the number, and a number without a name is a value too: it can come from a newer edition of the message.
```smalltalk
schema := CELProtobufSchema new.
schema enum: 'shop.Status' values: { 'UNKNOWN' -> 0. 'OPEN' -> 1 }.
environment := CELEnvironment new schema: schema.
kind := environment messageKindNamed: 'shop.Status'.
kind type. ""int""
kind valueFromRule: 7 named: 'The field' in: (environment runWith: Dictionary new) ""7""
```
"
Class {
	#name : 'CELEnumKind',
	#superclass : 'CELFieldKind',
	#instVars : [
		'definition'
	],
	#category : 'CEL-Protobuf',
	#package : 'CEL',
	#tag : 'Protobuf'
}

{ #category : 'instance creation' }
CELEnumKind class >> on: aDefinition [

	^ self new setDefinition: aDefinition
]

{ #category : 'private' }
CELEnumKind >> checked: anInteger named: aLabel [
	"A number without a name is a value too, if it has at most 32 bits."

	^ (anInteger between: -2147483648 and: 2147483647)
		  ifTrue: [ anInteger ]
		  ifFalse: [
				  CELFailure kind: #overflow message: ('{1} is out of range for the enumeration "{2}"' format: {
							   aLabel.
							   definition name }) ]
]

{ #category : 'accessing' }
CELEnumKind >> default [

	^ definition default
]

{ #category : 'accessing' }
CELEnumKind >> definition [

	^ definition
]

{ #category : 'converting' }
CELEnumKind >> describe: aValue with: aDescriber [
	"The name says more than the number, but a rule sees only the number."

	aDescriber describe: aValue.
	(definition nameOf: aValue) ifNotNil: [ :name | aDescriber write: ' (' , name , ')' ]
]

{ #category : 'testing' }
CELEnumKind >> hasPresence [

	^ false
]

{ #category : 'testing' }
CELEnumKind >> isDefault: aValue [

	^ aValue = definition default
]

{ #category : 'private' }
CELEnumKind >> isNullValue [
	"The enumeration of Protobuf that stands for the null of JSON."

	^ definition name = 'google.protobuf.NullValue'
]

{ #category : 'converting' }
CELEnumKind >> jsonFor: aValue in: aRun [

	self isNullValue ifTrue: [ ^ nil ].
	^ (definition nameOf: aValue) ifNil: [ aValue asFloat ]
]

{ #category : 'initialization' }
CELEnumKind >> setDefinition: aDefinition [

	definition := aDefinition.
	type := CELType int
]

{ #category : 'converting' }
CELEnumKind >> valueFromProgram: anObject named: aLabel in: aRun [

	| value |
	value := type valueOf: anObject named: aLabel in: aRun.
	^ value isCELValue
		  ifTrue: [ self checked: value named: aLabel ]
		  ifFalse: [ value ]
]

{ #category : 'converting' }
CELEnumKind >> valueFromRule: aValue named: aLabel in: aRun [

	(aValue isNil and: [ self isNullValue ]) ifTrue: [ ^ 0 ].
	^ (type accepts: aValue celType)
		  ifTrue: [ self checked: aValue named: aLabel ]
		  ifFalse: [ self mismatch: aValue named: aLabel ]
]
