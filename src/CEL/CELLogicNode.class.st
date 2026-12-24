"
I am a chain of two or more operands with `&&`, or with `||`. I keep the whole chain in one node, because the order of the operands does not change my value, and because a long chain must not count as a deep expression.

```smalltalk
(CELParser parse: 'a || b || c') operands size. ""3""
```
"
Class {
	#name : 'CELLogicNode',
	#superclass : 'CELNode',
	#instVars : [
		'operator',
		'operands'
	],
	#category : 'CEL-Tree',
	#package : 'CEL',
	#tag : 'Tree'
}

{ #category : 'visiting' }
CELLogicNode >> acceptVisitor: aVisitor [

	^ aVisitor visitLogic: self
]

{ #category : 'accessing' }
CELLogicNode >> children [

	^ operands
]

{ #category : 'testing' }
CELLogicNode >> isAnd [

	^ operator = '&&'
]

{ #category : 'accessing' }
CELLogicNode >> operands [

	^ operands
]

{ #category : 'accessing' }
CELLogicNode >> operands: anObject [

	operands := anObject
]

{ #category : 'accessing' }
CELLogicNode >> operator [

	^ operator
]

{ #category : 'accessing' }
CELLogicNode >> operator: anObject [

	operator := anObject
]

{ #category : 'accessing' }
CELLogicNode >> precedence [

	^ self isAnd
		  ifTrue: [ 3 ]
		  ifFalse: [ 2 ]
]
