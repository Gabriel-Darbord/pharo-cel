"
I make a list, as in `[1, 2, 3]`. An element after a question mark, as in `[?x]`, is an optional value: when it is empty, the list has no such element.

```smalltalk
(CELEnvironment extended parse: '[1, 2, 3]') elements size ""3""
```
"
Class {
	#name : 'CELListNode',
	#superclass : 'CELNode',
	#instVars : [
		'elements',
		'optionalIndexes'
	],
	#category : 'CEL-Tree',
	#package : 'CEL',
	#tag : 'Tree'
}

{ #category : 'visiting' }
CELListNode >> acceptVisitor: aVisitor [

	^ aVisitor visitList: self
]

{ #category : 'testing' }
CELListNode >> canBeNumber [

	^ false
]

{ #category : 'testing' }
CELListNode >> canBeNumbers [

	^ elements isNotEmpty and: [ elements allSatisfy: [ :each | each canBeNumber ] ]
]

{ #category : 'accessing' }
CELListNode >> children [

	^ elements
]

{ #category : 'accessing' }
CELListNode >> elements [

	^ elements
]

{ #category : 'accessing' }
CELListNode >> elements: anObject [

	elements := anObject
]

{ #category : 'initialization' }
CELListNode >> initialize [

	super initialize.
	elements := #(  ).
	optionalIndexes := #(  )
]

{ #category : 'testing' }
CELListNode >> isMadeOfLiterals [

	^ self children allSatisfy: [ :each | each isMadeOfLiterals ]
]

{ #category : 'testing' }
CELListNode >> isOptionalAt: anInteger [

	^ optionalIndexes includes: anInteger
]

{ #category : 'accessing' }
CELListNode >> listElements [

	^ elements
]

{ #category : 'accessing' }
CELListNode >> optionalIndexes [
	"A set, because each element is looked up in it."

	^ optionalIndexes
]

{ #category : 'accessing' }
CELListNode >> optionalIndexes: aCollection [

	optionalIndexes := aCollection asSet
]
