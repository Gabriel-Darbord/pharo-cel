"
I choose one of two expressions, as in `age >= 18 ? ""adult"" : ""minor""`.

```smalltalk
(CELEnvironment extended parse: '1 > 2 ? ""a"" : ""b""') falseNode """"""b""""""
```
"
Class {
	#name : 'CELConditionalNode',
	#superclass : 'CELNode',
	#instVars : [
		'condition',
		'trueNode',
		'falseNode'
	],
	#category : 'CEL-Tree',
	#package : 'CEL',
	#tag : 'Tree'
}

{ #category : 'visiting' }
CELConditionalNode >> acceptVisitor: aVisitor [

	^ aVisitor visitConditional: self
]

{ #category : 'accessing' }
CELConditionalNode >> children [

	^ {
		  condition.
		  trueNode.
		  falseNode }
]

{ #category : 'accessing' }
CELConditionalNode >> condition [

	^ condition
]

{ #category : 'accessing' }
CELConditionalNode >> condition: anObject [

	condition := anObject
]

{ #category : 'accessing' }
CELConditionalNode >> falseNode [

	^ falseNode
]

{ #category : 'accessing' }
CELConditionalNode >> falseNode: anObject [

	falseNode := anObject
]

{ #category : 'accessing' }
CELConditionalNode >> precedence [

	^ 1
]

{ #category : 'accessing' }
CELConditionalNode >> trueNode [

	^ trueNode
]

{ #category : 'accessing' }
CELConditionalNode >> trueNode: anObject [

	trueNode := anObject
]
