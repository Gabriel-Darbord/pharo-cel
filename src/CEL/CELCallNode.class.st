"
I call a function. With a target I am written as `target.function(arguments)`, and without as `function(arguments)`.

After the types are checked, I know the overloads of the function that fit the types of the arguments.

```smalltalk
(CELParser parse: 'name.startsWith(""A"")') function. ""'startsWith'""
```
"
Class {
	#name : 'CELCallNode',
	#superclass : 'CELNode',
	#instVars : [
		'function',
		'target',
		'arguments',
		'overloads'
	],
	#category : 'CEL-Tree',
	#package : 'CEL',
	#tag : 'Tree'
}

{ #category : 'visiting' }
CELCallNode >> acceptVisitor: aVisitor [

	^ aVisitor visitCall: self
]

{ #category : 'accessing' }
CELCallNode >> arguments [

	^ arguments
]

{ #category : 'accessing' }
CELCallNode >> arguments: anObject [

	arguments := anObject
]

{ #category : 'accessing' }
CELCallNode >> children [

	^ target ifNil: [ arguments ] ifNotNil: [ { target } , arguments ]
]

{ #category : 'accessing' }
CELCallNode >> function [

	^ function
]

{ #category : 'accessing' }
CELCallNode >> function: anObject [

	function := anObject
]

{ #category : 'accessing' }
CELCallNode >> functionSign [
	"The name of my function as somebody writes it."

	^ function
]

{ #category : 'accessing' }
CELCallNode >> overloads [

	^ overloads
]

{ #category : 'accessing' }
CELCallNode >> overloads: anObject [

	overloads := anObject
]

{ #category : 'accessing' }
CELCallNode >> precedence [

	^ 8
]

{ #category : 'testing' }
CELCallNode >> startsWithDigit [

	^ target isNotNil and: [ target startsWithDigit ]
]

{ #category : 'accessing' }
CELCallNode >> target [

	^ target
]

{ #category : 'accessing' }
CELCallNode >> target: anObject [

	target := anObject
]
