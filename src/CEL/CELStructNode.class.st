"
I make a message of Protobuf, as in `google.protobuf.Int32Value{value: 1}`. The library knows only the messages that stand for a value of CEL.

```smalltalk
(CELEnvironment extended parse: 'google.protobuf.Int64Value{value: 1}') typeName ""'google.protobuf.Int64Value'""
```
"
Class {
	#name : 'CELStructNode',
	#superclass : 'CELNode',
	#instVars : [
		'typeName',
		'entries',
		'reference'
	],
	#category : 'CEL-Tree',
	#package : 'CEL',
	#tag : 'Tree'
}

{ #category : 'visiting' }
CELStructNode >> acceptVisitor: aVisitor [

	^ aVisitor visitStruct: self
]

{ #category : 'testing' }
CELStructNode >> canBeNumber [

	^ false
]

{ #category : 'accessing' }
CELStructNode >> children [

	^ entries collect: [ :entry | entry value ]
]

{ #category : 'accessing' }
CELStructNode >> entries [

	^ entries
]

{ #category : 'accessing' }
CELStructNode >> entries: anObject [

	entries := anObject
]

{ #category : 'accessing' }
CELStructNode >> reference [

	^ reference
]

{ #category : 'accessing' }
CELStructNode >> reference: anObject [

	reference := anObject
]

{ #category : 'accessing' }
CELStructNode >> typeName [

	^ typeName
]

{ #category : 'accessing' }
CELStructNode >> typeName: anObject [

	typeName := anObject
]
