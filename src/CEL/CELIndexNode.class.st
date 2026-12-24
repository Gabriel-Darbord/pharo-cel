"
I take an element of a list or a map, as in `roles[0]`. With `roles[?0]` I give an optional value, which is empty when there is no such element.

```smalltalk
(CELParser parse: 'roles[0]') function. ""'_[_]'""
```
"
Class {
	#name : 'CELIndexNode',
	#superclass : 'CELOperatorNode',
	#category : 'CEL-Tree',
	#package : 'CEL',
	#tag : 'Tree'
}

{ #category : 'visiting' }
CELIndexNode >> acceptVisitor: aVisitor [

	^ aVisitor visitIndex: self
]

{ #category : 'accessing' }
CELIndexNode >> functionSign [

	^ '[]'
]

{ #category : 'accessing' }
CELIndexNode >> index [

	^ arguments second
]

{ #category : 'testing' }
CELIndexNode >> isOptional [

	^ function = '_[?_]'
]

{ #category : 'accessing' }
CELIndexNode >> operand [

	^ arguments first
]

{ #category : 'accessing' }
CELIndexNode >> precedence [

	^ 8
]

{ #category : 'testing' }
CELIndexNode >> startsWithDigit [

	^ self operand startsWithDigit
]
