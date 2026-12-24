"
I make a map, for the macros `transformMap` and `transformMapEntry`. My transform gives the new value of each key, or, when I give an entry, a map that I add to the result.

```smalltalk
(CELEnvironment extended parse: '{""a"": 1}.transformMap(k, v, v + 1)') transform ""v + 1""
```
"
Class {
	#name : 'CELMapEntriesNode',
	#superclass : 'CELComprehensionNode',
	#instVars : [
		'filter',
		'transform',
		'givesEntry'
	],
	#category : 'CEL-Tree',
	#package : 'CEL',
	#tag : 'Tree'
}

{ #category : 'visiting' }
CELMapEntriesNode >> acceptVisitor: aVisitor [

	^ aVisitor visitMapEntries: self
]

{ #category : 'accessing' }
CELMapEntriesNode >> bodies [

	^ {
		  filter.
		  transform } reject: [ :each | each isNil ]
]

{ #category : 'accessing' }
CELMapEntriesNode >> filter [

	^ filter
]

{ #category : 'accessing' }
CELMapEntriesNode >> filter: anObject [

	filter := anObject
]

{ #category : 'accessing' }
CELMapEntriesNode >> givesEntry [

	^ givesEntry
]

{ #category : 'accessing' }
CELMapEntriesNode >> givesEntry: anObject [

	givesEntry := anObject
]

{ #category : 'accessing' }
CELMapEntriesNode >> transform [

	^ transform
]

{ #category : 'accessing' }
CELMapEntriesNode >> transform: anObject [

	transform := anObject
]
