"
I am a name whose value is always the same, such as the name of a type.

```smalltalk
(CELConstant named: 'limit' type: CELType int value: 3) value ""3""
```
"
Class {
	#name : 'CELConstant',
	#superclass : 'CELDeclaration',
	#instVars : [
		'value'
	],
	#category : 'CEL-Evaluation',
	#package : 'CEL',
	#tag : 'Evaluation'
}

{ #category : 'instance creation' }
CELConstant class >> named: aString type: aType value: anObject [

	^ (self named: aString type: aType) setValue: anObject
]

{ #category : 'estimating' }
CELConstant >> cost [

	^ 0
]

{ #category : 'initialization' }
CELConstant >> setValue: anObject [

	value := anObject
]

{ #category : 'estimating' }
CELConstant >> shapeWith: aHints [
	"The value is known, so its size is."

	| shape |
	shape := super shapeWith: aHints.
	^ (value celType == CELType int or: [ value celType == CELType string or: [ value celType == CELType bytes ] ])
		  ifTrue: [ CELShape ofLiteral: value ]
		  ifFalse: [ shape size: (CELRange exactly: value celSize) ]
]

{ #category : 'planning' }
CELConstant >> stepIn: aPlanner [

	^ CELConstantStep new
		  value: value;
		  yourself
]

{ #category : 'evaluating' }
CELConstant >> value [

	^ value
]
