"
I am a message of Protobuf as plain data: the full name of its type, and the values of the fields that are set. A field that is not in me is not set. I need no class for the message.

```smalltalk
record := CELRecord type: 'shop.Order' fields: { 'limit' -> 0 }.
record at: 'limit' ifAbsent: [ nil ]. ""0""
record at: 'status' ifAbsent: [ nil ]. ""nil""
record = (CELRecord type: 'shop.Order' fields: { 'limit' -> 0 }) ""true""
```

A rule that writes a message gives one of me, unless the definition of the message names a class. A CELProtobufSchema says what the fields are.

What a library for Protobuf read but does not know can be in my unknown fields. Two messages with different ones are not equal.
"
Class {
	#name : 'CELRecord',
	#superclass : 'Object',
	#instVars : [
		'typeName',
		'fields',
		'unknownFields'
	],
	#category : 'CEL-Protobuf',
	#package : 'CEL',
	#tag : 'Protobuf'
}

{ #category : 'instance creation' }
CELRecord class >> type: aName fields: aDictionaryOrAssociations [
	"The name of the type is the full one."

	^ self new setType: aName fields: aDictionaryOrAssociations asDictionary
]

{ #category : 'comparing' }
CELRecord >> = anObject [

	self == anObject ifTrue: [ ^ true ].
	^ self class = anObject class and: [
		  typeName = anObject typeName and: [ fields = anObject fields and: [ unknownFields = anObject unknownFields ] ] ]
]

{ #category : 'values' }
CELRecord >> asCELValueIn: aRun [

	^ aRun messageFor: self
]

{ #category : 'accessing' }
CELRecord >> at: aName ifAbsent: aBlock [

	^ fields at: aName ifAbsent: aBlock
]

{ #category : 'accessing' }
CELRecord >> fields [

	^ fields
]

{ #category : 'comparing' }
CELRecord >> hash [

	^ typeName hash bitXor: fields hash
]

{ #category : 'printing' }
CELRecord >> printOn: aStream [

	aStream << typeName << '{'.
	fields keys sorted
		do: [ :each |
				(aStream << each)
					<< ': ';
					print: (fields at: each) ]
		separatedBy: [ aStream << ', ' ].
	aStream << '}'
]

{ #category : 'initialization' }
CELRecord >> setType: aName fields: aDictionary [

	typeName := aName.
	fields := aDictionary
]

{ #category : 'accessing' }
CELRecord >> typeName [

	^ typeName
]

{ #category : 'accessing' }
CELRecord >> unknownFields [
	"What the library for Protobuf read but does not know, or nil."

	^ unknownFields
]

{ #category : 'accessing' }
CELRecord >> unknownFields: anObject [

	unknownFields := anObject
]
