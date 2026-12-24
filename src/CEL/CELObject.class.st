"
I stand for an object of the program while a rule runs. The rule never has the object itself: it asks me, and I send only the messages that the class of the object declares. If the class declares nothing, I answer nothing.
"
Class {
	#name : 'CELObject',
	#superclass : 'Object',
	#instVars : [
		'object',
		'type'
	],
	#category : 'CEL-Values',
	#package : 'CEL',
	#tag : 'Values'
}

{ #category : 'instance creation' }
CELObject class >> on: anObject type: aType [

	^ self basicNew setObject: anObject type: aType
]

{ #category : 'values' }
CELObject >> asCELValueIn: aRun [

	^ self
]

{ #category : 'converting' }
CELObject >> asPharoValueIn: aRun [

	^ object
]

{ #category : 'values' }
CELObject >> celEquals: aValue in: aRun [
	"Two objects are equal if they are the same one. To send `=` to them would be to send what they did not declare."

	^ aValue celType == type and: [ aValue object == object ]
]

{ #category : 'values' }
CELObject >> celFieldAt: aName in: aRun [

	^ type valueOfField: aName of: object in: aRun
]

{ #category : 'values' }
CELObject >> celHasFieldAt: aName in: aRun [
	"A field that holds nil is not set."

	| value |
	value := self celFieldAt: aName in: aRun.
	^ value isCELValue
		  ifTrue: [ value isNotNil ]
		  ifFalse: [ value ]
]

{ #category : 'values' }
CELObject >> celOptionalFieldAt: aName in: aRun [

	| value |
	value := self celFieldAt: aName in: aRun.
	value isCELValue ifFalse: [ ^ value ].
	^ value ifNil: [ CELOptional none ] ifNotNil: [ CELOptional with: value ]
]

{ #category : 'values' }
CELObject >> celType [

	^ type
]

{ #category : 'accessing' }
CELObject >> object [

	^ object
]

{ #category : 'printing' }
CELObject >> printOn: aStream [

	super printOn: aStream.
	aStream << '('.
	aStream print: type.
	aStream << ')'
]

{ #category : 'initialization' }
CELObject >> setObject: anObject type: aType [

	object := anObject.
	type := aType
]

{ #category : 'accessing' }
CELObject >> type [

	^ type
]
