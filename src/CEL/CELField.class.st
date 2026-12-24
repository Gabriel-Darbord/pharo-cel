"
I am a field that a rule can read from the objects of a class. My reader is the selector of a message or a block. A field that is nil is not set: `has(user.nickname)` is false then.

```smalltalk
CELField named: 'age' type: CELType int reader: #age ""age: int""
```
"
Class {
	#name : 'CELField',
	#superclass : 'Object',
	#instVars : [
		'name',
		'type',
		'reader'
	],
	#category : 'CEL-Objects',
	#package : 'CEL',
	#tag : 'Objects'
}

{ #category : 'instance creation' }
CELField class >> named: aString type: aType reader: aValuable [
	"The reader is a selector without arguments, or a block that gets the object."

	^ self new setName: aString type: aType reader: aValuable
]

{ #category : 'reading' }
CELField >> isSetIn: anObject [
	"Answer true, false or a failure. A field that is nil is not set."

	| value |
	value := self rawValueOf: anObject.
	^ value isCELValue
		  ifTrue: [ value isNotNil ]
		  ifFalse: [ value ]
]

{ #category : 'accessing' }
CELField >> name [

	^ name
]

{ #category : 'reading' }
CELField >> optionalValueOf: anObject in: aRun [

	| raw value |
	raw := self rawValueOf: anObject.
	raw ifNil: [ ^ CELOptional none ].
	value := self valueFor: raw in: aRun.
	^ value isCELValue
		  ifTrue: [ CELOptional with: value ]
		  ifFalse: [ value ]
]

{ #category : 'printing' }
CELField >> printOn: aStream [

	aStream
		<< name;
		<< ': ';
		print: type
]

{ #category : 'reading' }
CELField >> rawValueOf: anObject [
	"Answer what the object answers, or a failure. What went wrong is told to the program only."

	^ [ reader value: anObject ]
		  on: CELInterruption errorsOfTheProgram
		  do: [ :error | CELFailure kind: #functionError message: ('The field "{1}" could not be read' format: { name }) cause: error ]
]

{ #category : 'accessing' }
CELField >> reader [

	^ reader
]

{ #category : 'initialization' }
CELField >> setName: aString type: aType reader: aValuable [

	name := aString.
	type := aType.
	reader := aValuable
]

{ #category : 'accessing' }
CELField >> type [

	^ type
]

{ #category : 'reading' }
CELField >> valueFor: anObject in: aRun [

	^ type valueOf: anObject named: name in: aRun
]

{ #category : 'reading' }
CELField >> valueOf: anObject in: aRun [

	| value |
	value := self rawValueOf: anObject.
	value isCELValue ifFalse: [ ^ value ].
	(value isNil and: [ type isNullable not ]) ifTrue: [
		^ CELFailure kind: #noSuchField message: ('The field "{1}" is not set' format: { name }) ].
	^ self valueFor: value in: aRun
]
