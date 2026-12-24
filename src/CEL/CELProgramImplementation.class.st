"
I run a function with code of the program. The code gets plain objects of Pharo, and I check that its result has the type that was declared. An error in the code becomes an error of the rule.

```smalltalk
(CELEnvironment new
	 function: 'broken() -> int' do: [ 1 foo ];
	 compile: 'broken()') valueWith: {  } ""CELEvaluationError: The function failed""
```
"
Class {
	#name : 'CELProgramImplementation',
	#superclass : 'Object',
	#instVars : [
		'resultType'
	],
	#category : 'CEL-Library',
	#package : 'CEL',
	#tag : 'Library'
}

{ #category : 'testing' }
CELProgramImplementation >> doesSameAs: anImplementation [

	^ self == anImplementation
]

{ #category : 'estimating' }
CELProgramImplementation >> estimatedSpendingFor: shapes [
	"The arguments become objects of Pharo, and the result a value of the rule."

	| result |
	result := self shapeOfResult: resultType sizes: #(  ) parameters: #(  ) shapes: #(  ).
	^ shapes inject: result readingCost into: [ :sum :shape | sum + shape weight ]
]

{ #category : 'initialization' }
CELProgramImplementation >> resultType: aType [

	resultType := aType
]

{ #category : 'evaluating' }
CELProgramImplementation >> resultWithArguments: anArray [

	^ self subclassResponsibility
]

{ #category : 'accessing' }
CELProgramImplementation >> selector [
	"The message that I send, or nil."

	^ nil
]

{ #category : 'estimating' }
CELProgramImplementation >> shapeOfResult: aType sizes: sizes parameters: types shapes: shapes [
	"Nobody can say what the program answers, but its type is checked."

	^ CELParameterShapes new shapeOf: aType sizes: sizes
]

{ #category : 'evaluating' }
CELProgramImplementation >> valueWithArguments: values in: aRun [
	"The program gets objects of Pharo, as if there were no rule. When it fails, the rule has an error and the program goes on. What failed is told to the program only."

	| arguments result |
	arguments := values collect: [ :each | each asPharoValueIn: aRun ].
	result := [ self resultWithArguments: arguments ]
		          on: CELInterruption errorsOfTheProgram
		          do: [ :error | ^ CELFailure kind: #functionError message: 'The function failed' cause: error ].
	^ resultType valueOf: result named: 'The result of the function' in: aRun
]
