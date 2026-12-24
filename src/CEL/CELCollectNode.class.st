"
I make a list, for the macros `map`, `filter` and `transformList`. I leave out the elements that do not fulfil my filter, if I have one. I put what my transform gives in the list, or the element itself if I have none.

```smalltalk
(CELEnvironment extended parse: '[1, 2, 3].filter(x, x > 1)') filter ""x > 1""
```
"
Class {
	#name : 'CELCollectNode',
	#superclass : 'CELComprehensionNode',
	#instVars : [
		'filter',
		'transform'
	],
	#category : 'CEL-Tree',
	#package : 'CEL',
	#tag : 'Tree'
}

{ #category : 'visiting' }
CELCollectNode >> acceptVisitor: aVisitor [

	^ aVisitor visitCollect: self
]

{ #category : 'accessing' }
CELCollectNode >> bodies [

	^ {
		  filter.
		  transform } reject: [ :each | each isNil ]
]

{ #category : 'accessing' }
CELCollectNode >> filter [

	^ filter
]

{ #category : 'accessing' }
CELCollectNode >> filter: anObject [

	filter := anObject
]

{ #category : 'accessing' }
CELCollectNode >> transform [

	^ transform
]

{ #category : 'accessing' }
CELCollectNode >> transform: anObject [

	transform := anObject
]
