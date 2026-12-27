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
CELStructNode >> repeatedEntry [
	"Answer the first entry whose field an entry before it has too, or nil. That is an error, also if one of them turns out to have no value."

	| names |
	names := Set new.
	^ entries
		  detect: [ :entry |
				  (names includes: entry key) or: [
						  names add: entry key.
						  false ] ]
		  ifNone: [ nil ]
]

{ #category : 'accessing' }
CELStructNode >> typeName [

	^ typeName
]

{ #category : 'accessing' }
CELStructNode >> typeName: anObject [

	typeName := anObject
]
