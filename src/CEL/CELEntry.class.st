"
I am one entry of a map or of a message: a key and a value. In a map, my key is a node. In a message, my key is the name of the field. When I am optional, my value is an optional value, and an empty one leaves the entry out.

```smalltalk
(CELEnvironment extended parse: '{""name"": ""Ada"", ""age"": 36}') entries first """"""name"""": """"Ada""""""
```
"
Class {
	#name : 'CELEntry',
	#superclass : 'Object',
	#instVars : [
		'key',
		'value',
		'isOptional',
		'position'
	],
	#category : 'CEL-Tree',
	#package : 'CEL',
	#tag : 'Tree'
}

{ #category : 'accessing' }
CELEntry >> isOptional [

	^ isOptional
]

{ #category : 'accessing' }
CELEntry >> isOptional: anObject [

	isOptional := anObject
]

{ #category : 'accessing' }
CELEntry >> key [

	^ key
]

{ #category : 'accessing' }
CELEntry >> key: anObject [

	key := anObject
]

{ #category : 'accessing' }
CELEntry >> position [
	"Where my key begins in the text of the rule."

	^ position
]

{ #category : 'accessing' }
CELEntry >> position: anInteger [

	position := anInteger
]

{ #category : 'printing' }
CELEntry >> printOn: aStream [

	isOptional ifTrue: [ aStream << '?' ].
	aStream
		print: key;
		<< ': ';
		print: value
]

{ #category : 'evaluating' }
CELEntry >> value [

	^ value
]

{ #category : 'accessing' }
CELEntry >> value: anObject [

	value := anObject
]
