"
I answer the value of a variable of the program.

```smalltalk
(CELEnvironment new variable: 'x' type: 'int'; compile: 'x') step class ""CELVariableStep""
```
"
Class {
	#name : 'CELVariableStep',
	#superclass : 'CELStep',
	#instVars : [
		'index',
		'variable'
	],
	#category : 'CEL-Evaluation',
	#package : 'CEL',
	#tag : 'Evaluation'
}

{ #category : 'accessing' }
CELVariableStep >> index [

	^ index
]

{ #category : 'accessing' }
CELVariableStep >> index: anObject [

	index := anObject
]

{ #category : 'testing' }
CELVariableStep >> isBoundIn: aRun [

	^ aRun binds: variable name
]

{ #category : 'evaluating' }
CELVariableStep >> valueIn: aRun [

	| value |
	aRun spend: 1.
	value := aRun globalAt: index for: variable.
	^ value isCELValue
		  ifTrue: [ value ]
		  ifFalse: [ value atPosition: position ]
]

{ #category : 'accessing' }
CELVariableStep >> variable [

	^ variable
]

{ #category : 'accessing' }
CELVariableStep >> variable: anObject [

	variable := anObject
]
