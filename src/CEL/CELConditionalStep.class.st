"
I evaluate the condition and only one of the two branches.

```smalltalk
(CELEnvironment extended compile: '1 > 2 ? ""a"" : ""b""') step class ""CELConditionalStep""
```
"
Class {
	#name : 'CELConditionalStep',
	#superclass : 'CELStep',
	#instVars : [
		'condition',
		'trueStep',
		'falseStep'
	],
	#category : 'CEL-Evaluation',
	#package : 'CEL',
	#tag : 'Evaluation'
}

{ #category : 'accessing' }
CELConditionalStep >> condition [

	^ condition
]

{ #category : 'accessing' }
CELConditionalStep >> condition: anObject [

	condition := anObject
]

{ #category : 'accessing' }
CELConditionalStep >> falseStep [

	^ falseStep
]

{ #category : 'accessing' }
CELConditionalStep >> falseStep: anObject [

	falseStep := anObject
]

{ #category : 'accessing' }
CELConditionalStep >> trueStep [

	^ trueStep
]

{ #category : 'accessing' }
CELConditionalStep >> trueStep: anObject [

	trueStep := anObject
]

{ #category : 'evaluating' }
CELConditionalStep >> valueIn: aRun [

	| value |
	value := condition valueIn: aRun.
	value == true ifTrue: [ ^ trueStep valueIn: aRun ].
	value == false ifTrue: [ ^ falseStep valueIn: aRun ].
	^ value isCELValue
		  ifTrue: [ self noOverloadOf: '?:' for: { value } ]
		  ifFalse: [ value ]
]
