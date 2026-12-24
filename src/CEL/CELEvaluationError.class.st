"
I tell a program that a rule gave an error instead of a value.

```smalltalk
[ CEL evaluate: '1 / 0' ] on: CELEvaluationError do: [ :error | error kind ] ""#divisionByZero""
```

My cause is the exception of the program's own code, when it was this code that failed.
"
Class {
	#name : 'CELEvaluationError',
	#superclass : 'CELException',
	#instVars : [
		'failure'
	],
	#category : 'CEL-Errors',
	#package : 'CEL',
	#tag : 'Errors'
}

{ #category : 'accessing' }
CELEvaluationError >> cause [

	^ failure cause
]

{ #category : 'accessing' }
CELEvaluationError >> failure [

	^ failure
]

{ #category : 'accessing' }
CELEvaluationError >> failure: aFailure [

	failure := aFailure
]

{ #category : 'accessing' }
CELEvaluationError >> kind [
	"A symbol such as #divisionByZero, for a program that wants to tell errors apart."

	^ failure kind
]

{ #category : 'accessing' }
CELEvaluationError >> messageText [

	^ failure messageText
]

{ #category : 'accessing' }
CELEvaluationError >> position [
	"The place of the operation in the text of the rule, counted from 1."

	^ failure position
]
