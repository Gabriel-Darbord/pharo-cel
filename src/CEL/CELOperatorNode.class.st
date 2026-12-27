"
I am an operator with one or two operands. I am a call to a function whose name shows the places of the operands, such as `_+_` or `-_`, as in the other implementations of CEL.

```smalltalk
(CELParser parse: '1 + 2') function. ""'_+_'""
```
"
Class {
	#name : 'CELOperatorNode',
	#superclass : 'CELCallNode',
	#classInstVars : [
		'operators'
	],
	#category : 'CEL-Tree',
	#package : 'CEL',
	#tag : 'Tree'
}

{ #category : 'accessing' }
CELOperatorNode class >> binaryFunctionFor: aSign [
	"Answer the function that is written so between two operands, or nil."

	self operators keysAndValuesDo: [ :function :operator |
		(operator first = aSign and: [ operator third = 2 ]) ifTrue: [ ^ function ] ].
	^ nil
]

{ #category : 'accessing' }
CELOperatorNode class >> operators [
	"For each function that is written as an operator: its sign, how strongly it binds, and its number of operands."

	^ operators ifNil: [
			  operators := Dictionary newFromPairs:
				               #( '_==_' #( '==' 4 2 ) '_!=_' #( '!=' 4 2 ) '_<_' #( '<' 4 2 ) '_<=_' #( '<=' 4 2 ) '_>_' #( '>' 4 2 )
				                  '_>=_' #( '>=' 4 2 ) '@in' #( 'in' 4 2 ) '_+_' #( '+' 5 2 ) '_-_' #( '-' 5 2 ) '_*_' #( '*' 6 2 )
				                  '_/_' #( '/' 6 2 ) '_%_' #( '%' 6 2 ) '!_' #( '!' 7 1 ) '-_' #( '-' 7 1 ) ) ]
]

{ #category : 'class initialization' }
CELOperatorNode class >> reset [
	"See CEL class>>#reset."

	operators := nil
]

{ #category : 'accessing' }
CELOperatorNode class >> signOf: aFunctionName [
	"Answer the name of a function as somebody writes it: `+` for `_+_`."

	^ self operators at: aFunctionName ifPresent: [ :operator | operator first ] ifAbsent: [
			  (aFunctionName beginsWith: '_[')
				  ifTrue: [ '[]' ]
				  ifFalse: [ aFunctionName ] ]
]

{ #category : 'visiting' }
CELOperatorNode >> acceptVisitor: aVisitor [

	^ aVisitor visitOperator: self
]

{ #category : 'accessing' }
CELOperatorNode >> functionSign [

	^ self operator
]

{ #category : 'testing' }
CELOperatorNode >> isUnary [

	^ arguments size = 1
]

{ #category : 'accessing' }
CELOperatorNode >> operator [
	"The sign as it is written."

	^ (CELOperatorNode operators at: function) first
]

{ #category : 'accessing' }
CELOperatorNode >> precedence [

	^ (CELOperatorNode operators at: function) second
]
