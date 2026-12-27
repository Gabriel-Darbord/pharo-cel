"
I stand for an object of the program whose class is that of a message. I read a field when the rule asks for it, and convert it each time, so the object can change between two runs.
```smalltalk
schema := CELProtobufSchema new.
schema message: 'shop.Point' do: [ :point |
	point class: Point.
	point field: 'x' type: 'int32'; field: 'y' type: 'int32' ].
rule := CELEnvironment new
	        schema: schema;
	        variable: 'point' type: 'shop.Point';
	        compile: 'has(point.x) && point.y == 4'.
rule valueWith: { 'point' -> (3 @ 4) }. ""true""
rule valueWith: { 'point' -> (0 @ 4) } ""false""
```
An object that has two fields of one `oneof` is wrong. A rule that reads one of them gets an error, because I cannot know which one was meant.
"
Class {
	#name : 'CELNativeMessage',
	#superclass : 'CELMessage',
	#instVars : [
		'object'
	],
	#category : 'CEL-Protobuf',
	#package : 'CEL',
	#tag : 'Protobuf'
}

{ #category : 'instance creation' }
CELNativeMessage class >> on: anObject type: aType [

	^ self basicNew setObject: anObject type: aType
]

{ #category : 'converting' }
CELNativeMessage >> asPharoValueIn: aRun [

	^ object
]

{ #category : 'testing' }
CELNativeMessage >> has: aField [
	"Whether the object has something for the field, right or wrong."

	^ (self objectValueOf: aField) ~~ aField
]

{ #category : 'reading' }
CELNativeMessage >> isSet: aField by: aRaw in: aRun [

	^ aField isSetBy: aRaw in: aRun
]

{ #category : 'reading' }
CELNativeMessage >> keptValueOf: aField from: aRaw in: aRun [

	^ aField keptValueFrom: aRaw in: aRun
]

{ #category : 'accessing' }
CELNativeMessage >> object [

	^ object
]

{ #category : 'reading' }
CELNativeMessage >> objectValueOf: aField [
	"Answer what the object has, or the field itself, or a CELFailure."

	^ aField rawValueOf: object
]

{ #category : 'reading' }
CELNativeMessage >> rawValueOf: aField [
	"A message with two fields of one `oneof` is wrong, whichever a rule reads."

	| raw |
	raw := self objectValueOf: aField.
	raw == aField ifTrue: [ ^ raw ].
	^ (aField conflictIn: self) ifNil: [ raw ]
]

{ #category : 'initialization' }
CELNativeMessage >> setObject: anObject type: aType [

	object := anObject.
	type := aType
]

{ #category : 'accessing' }
CELNativeMessage >> unknownFields [

	^ self unknownFieldsFrom: (type unknownFieldsOf: object)
]

{ #category : 'private' }
CELNativeMessage >> unknownFieldsFrom: anObject [
	"No bytes are the same as nothing."

	^ (anObject isCollection and: [ anObject isEmpty ]) ifFalse: [ anObject ]
]
