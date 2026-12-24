"
I ask how many elements fulfil a condition. My kind is `#all`, `#exists` or `#existsOne`.

```smalltalk
(CELParser parse: '[1, 2].exists(x, x > 1)') kind. ""#exists""
```
"
Class {
	#name : 'CELQuantifierNode',
	#superclass : 'CELComprehensionNode',
	#instVars : [
		'kind',
		'condition'
	],
	#category : 'CEL-Tree',
	#package : 'CEL',
	#tag : 'Tree'
}

{ #category : 'visiting' }
CELQuantifierNode >> acceptVisitor: aVisitor [

	^ aVisitor visitQuantifier: self
]

{ #category : 'accessing' }
CELQuantifierNode >> bodies [

	^ { condition }
]

{ #category : 'accessing' }
CELQuantifierNode >> condition [

	^ condition
]

{ #category : 'accessing' }
CELQuantifierNode >> condition: anObject [

	condition := anObject
]

{ #category : 'accessing' }
CELQuantifierNode >> kind [

	^ kind
]

{ #category : 'accessing' }
CELQuantifierNode >> kind: anObject [

	kind := anObject
]
