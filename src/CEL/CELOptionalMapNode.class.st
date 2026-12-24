"
I am the macro `optMap` or `optFlatMap`: I compute something with the content of an optional value. When it is empty, I give an empty one too. When I am flat, my body gives an optional value itself.

```smalltalk
(CELEnvironment extended parse: 'optional.of(1).optMap(x, x + 1)') body ""x + 1""
```
"
Class {
	#name : 'CELOptionalMapNode',
	#superclass : 'CELMacroNode',
	#instVars : [
		'target',
		'name',
		'body',
		'isFlat'
	],
	#category : 'CEL-Tree',
	#package : 'CEL',
	#tag : 'Tree'
}

{ #category : 'visiting' }
CELOptionalMapNode >> acceptVisitor: aVisitor [

	^ aVisitor visitOptionalMap: self
]

{ #category : 'accessing' }
CELOptionalMapNode >> body [

	^ body
]

{ #category : 'accessing' }
CELOptionalMapNode >> body: anObject [

	body := anObject
]

{ #category : 'accessing' }
CELOptionalMapNode >> children [

	^ {
		  target.
		  body }
]

{ #category : 'accessing' }
CELOptionalMapNode >> isFlat [

	^ isFlat
]

{ #category : 'accessing' }
CELOptionalMapNode >> isFlat: anObject [

	isFlat := anObject
]

{ #category : 'accessing' }
CELOptionalMapNode >> name [

	^ name
]

{ #category : 'accessing' }
CELOptionalMapNode >> name: anObject [

	name := anObject
]

{ #category : 'accessing' }
CELOptionalMapNode >> target [

	^ target
]

{ #category : 'accessing' }
CELOptionalMapNode >> target: anObject [

	target := anObject
]
