"
I stop a rule at once, wherever it is. No operator of the rule can hide me, as `||` hides an error. My result is the CELFailure or the CELUnknown that the rule gives.

```smalltalk
(CELEnvironment new
	 limit: 3;
	 compile: '[1, 2, 3].size() > 2 || true') valueWith: {  } ""CELLimitExceeded: The rule costs more than 3""
```
"
Class {
	#name : 'CELInterruption',
	#superclass : 'CELException',
	#instVars : [
		'result'
	],
	#classInstVars : [
		'errorsOfTheProgram',
		'errorsOfValues'
	],
	#category : 'CEL-Errors',
	#package : 'CEL',
	#tag : 'Errors'
}

{ #category : 'accessing' }
CELInterruption class >> errorsOfTheProgram [
	"What can go wrong in code of the program that a rule calls. I am not one of them: I must reach the end of the rule. The set is kept, because each field that is read needs it."

	^ errorsOfTheProgram ifNil: [ errorsOfTheProgram := Error - self ]
]

{ #category : 'accessing' }
CELInterruption class >> errorsOfValues [
	"What an operation signals for an error inside of a value, but not that the rule costs too much."

	^ errorsOfValues ifNil: [ errorsOfValues := self - CELLimitExceeded ]
]

{ #category : 'class initialization' }
CELInterruption class >> reset [
	"See CEL class>>#reset."

	errorsOfTheProgram := nil.
	errorsOfValues := nil
]

{ #category : 'accessing' }
CELInterruption >> result [

	^ result
]

{ #category : 'accessing' }
CELInterruption >> result: anObject [

	result := anObject
]
