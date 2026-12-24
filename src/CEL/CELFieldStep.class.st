"
I read a field.

```smalltalk
(CELEnvironment new
	 variable: 'user' type: 'map<string, int>';
	 compile: 'user.age') step field ""'age'""
```
"
Class {
	#name : 'CELFieldStep',
	#superclass : 'CELStep',
	#instVars : [
		'operand',
		'field'
	],
	#category : 'CEL-Evaluation',
	#package : 'CEL',
	#tag : 'Evaluation'
}

{ #category : 'evaluating' }
CELFieldStep >> cost [
	"A name is short as a rule, but nothing says that it must be."

	^ 1 + field celReadingCost
]

{ #category : 'accessing' }
CELFieldStep >> field [

	^ field
]

{ #category : 'accessing' }
CELFieldStep >> field: anObject [

	field := anObject
]

{ #category : 'accessing' }
CELFieldStep >> operand [

	^ operand
]

{ #category : 'accessing' }
CELFieldStep >> operand: anObject [

	operand := anObject
]

{ #category : 'private' }
CELFieldStep >> read: aValue in: aRun [

	^ aValue celFieldAt: field in: aRun
]

{ #category : 'evaluating' }
CELFieldStep >> valueIn: aRun [

	| value |
	value := operand valueIn: aRun.
	value isCELValue ifFalse: [ ^ value ].
	aRun spend: self cost.
	value := self read: value in: aRun.
	^ value isCELValue
		  ifTrue: [ value ]
		  ifFalse: [ value atPosition: position ]
]
