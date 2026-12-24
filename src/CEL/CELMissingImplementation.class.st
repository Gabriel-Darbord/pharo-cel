"
I stand for the code of a function that is only declared. A rule that calls it can be checked, and it gives an error when it runs.

```smalltalk
(CELEnvironment new
	 addFunction: (CELFunction named: 'f' overloads: { (CELOverload named: 'f' parameters: {  } result: CELType int) });
	 compile: 'f()') valueWith: {  } ""CELEvaluationError: The function is declared, but it has no implementation""
```
"
Class {
	#name : 'CELMissingImplementation',
	#superclass : 'Object',
	#category : 'CEL-Library',
	#package : 'CEL',
	#tag : 'Library'
}

{ #category : 'testing' }
CELMissingImplementation >> doesSameAs: anImplementation [

	^ false
]

{ #category : 'estimating' }
CELMissingImplementation >> estimatedSpendingFor: shapes [
	"Nothing is known about what is not there."

	^ CELRange any
]

{ #category : 'estimating' }
CELMissingImplementation >> shapeOfResult: aType sizes: sizes parameters: types shapes: shapes [

	^ aType shapeWith: CELSizeHints none
]

{ #category : 'evaluating' }
CELMissingImplementation >> valueWithArguments: values in: aRun [

	^ CELFailure kind: #noSuchOverload message: 'The function is declared, but it has no implementation'
]
