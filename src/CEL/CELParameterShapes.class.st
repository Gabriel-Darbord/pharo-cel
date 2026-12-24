"
I remember the shapes that the type parameters of a function stand for in one call. So the elements of `[1, 2].reverse()` are those of the list.

```smalltalk
list := CELType listOf: (CELType parameter: 'T').
shapes := CELParameterShapes new.
shapes bind: list to: (CELListShape size: (CELRange from: 2 to: 2) elements: CELSingleShape new).
(shapes shapeOf: list sizes: { (CELRange from: 2 to: 2) }) equalityCost ""0 to 2""
```
"
Class {
	#name : 'CELParameterShapes',
	#superclass : 'Object',
	#instVars : [
		'shapes'
	],
	#category : 'CEL-Limits',
	#package : 'CEL',
	#tag : 'Limits'
}

{ #category : 'binding' }
CELParameterShapes >> bind: aType to: aShape [
	"What two arguments say of one parameter is put together."

	aType isTypeParameter ifTrue: [
			shapes at: aType name put: (shapes
					 at: aType name
					 ifPresent: [ :shape | shape or: aShape ]
					 ifAbsent: [ aShape ]).
			^ self ].
	aType isMap ifTrue: [
			self bind: aType first to: aShape keys.
			^ self bind: aType last to: aShape elements ].
	aType isList ifTrue: [ ^ self bind: aType first to: aShape elements ].
	aType isOptional ifTrue: [ self bind: aType first to: aShape contents ]
]

{ #category : 'private' }
CELParameterShapes >> firstOf: sizes [

	^ sizes
		  ifEmpty: [ CELRange any ]
		  ifNotEmpty: [ sizes first ]
]

{ #category : 'initialization' }
CELParameterShapes >> initialize [

	super initialize.
	shapes := Dictionary new
]

{ #category : 'accessing' }
CELParameterShapes >> shapeOf: aType sizes: sizes [
	"Answer the shape of a result. The first size is that of the result, and the next one that of its elements. Of a type that no argument decides, such as in `optional.none()`, there is no value."

	| shape |
	aType isTypeParameter ifTrue: [ ^ shapes at: aType name ifAbsent: [ CELSingleShape new ] ].
	aType isOptional ifTrue: [ ^ CELOptionalShape value: (self shapeOf: aType first sizes: sizes) ].
	aType isMap ifTrue: [
			^ CELMapShape
				  size: (self firstOf: sizes)
				  keys: (self shapeOf: aType first sizes: #(  ))
				  elements: (self shapeOf: aType last sizes: (sizes allButFirst: (1 min: sizes size))) ].
	aType isList ifTrue: [
			^ CELListShape size: (self firstOf: sizes) elements: (self shapeOf: aType first sizes: (sizes allButFirst: (1 min: sizes size))) ].
	shape := aType shapeWith: CELSizeHints none.
	sizes ifNotEmpty: [ shape size: sizes first ].
	^ shape
]
