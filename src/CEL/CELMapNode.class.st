"
I make a map, as in `{""name"": ""Ada"", ""age"": 36}`.

```smalltalk
(CELEnvironment extended parse: '{""name"": ""Ada"", ""age"": 36}') entries size ""2""
```
"
Class {
	#name : 'CELMapNode',
	#superclass : 'CELNode',
	#instVars : [
		'entries'
	],
	#category : 'CEL-Tree',
	#package : 'CEL',
	#tag : 'Tree'
}

{ #category : 'visiting' }
CELMapNode >> acceptVisitor: aVisitor [

	^ aVisitor visitMap: self
]

{ #category : 'testing' }
CELMapNode >> canBeNumber [

	^ false
]

{ #category : 'accessing' }
CELMapNode >> children [

	^ entries flatCollect: [ :entry |
			  {
				  entry key.
				  entry value } ]
]

{ #category : 'accessing' }
CELMapNode >> entries [

	^ entries
]

{ #category : 'accessing' }
CELMapNode >> entries: anObject [

	entries := anObject
]

{ #category : 'testing' }
CELMapNode >> isMadeOfLiterals [

	^ self children allSatisfy: [ :each | each isMadeOfLiterals ]
]
