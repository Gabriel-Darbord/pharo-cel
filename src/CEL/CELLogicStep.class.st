"
I am `&&` or `||`. One false operand makes `&&` false, whatever the others are: an error or an unknown value in another operand does not matter. The same goes for true and `||`.

When no operand decides, an unknown value counts more than an error, because knowing it could make the error unimportant.

```smalltalk
(CELEnvironment extended compile: 'true && false') step decisive ""false""
```
"
Class {
	#name : 'CELLogicStep',
	#superclass : 'CELStep',
	#instVars : [
		'operands',
		'decisive'
	],
	#category : 'CEL-Evaluation',
	#package : 'CEL',
	#tag : 'Evaluation'
}

{ #category : 'accessing' }
CELLogicStep >> decisive [

	^ decisive
]

{ #category : 'accessing' }
CELLogicStep >> decisive: anObject [

	decisive := anObject
]

{ #category : 'private' }
CELLogicStep >> noOverload: aValue [

	^ self
		  noOverloadOf: (decisive
				   ifTrue: [ '||' ]
				   ifFalse: [ '&&' ])
		  for: { aValue }
]

{ #category : 'accessing' }
CELLogicStep >> operands [

	^ operands
]

{ #category : 'accessing' }
CELLogicStep >> operands: anObject [

	operands := anObject
]

{ #category : 'evaluating' }
CELLogicStep >> valueIn: aRun [

	| failure unknown |
	1 to: operands size do: [ :index |
			| value |
			value := (operands at: index) valueIn: aRun.
			value == decisive ifTrue: [ ^ value ].
			value == decisive not ifFalse: [
					value isCELValue
						ifTrue: [ failure ifNil: [ failure := self noOverload: value ] ]
						ifFalse: [
								value isUnknown
									ifTrue: [ unknown := unknown
																	  ifNil: [ value ]
																	  ifNotNil: [ unknown mergedWith: value ] ]
									ifFalse: [ failure ifNil: [ failure := value ] ] ] ] ].
	^ unknown ifNil: [ failure ifNil: [ decisive not ] ]
]
