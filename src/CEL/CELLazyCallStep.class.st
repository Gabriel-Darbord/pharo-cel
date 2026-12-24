"
I call a function whose last argument is only evaluated when it is needed, as in `a.orValue(b)`. A library declares such a function with the pragma `<celLazy:>`, and its method gets a block for the last argument.

```smalltalk
(CELEnvironment extended compile: 'optional.none().orValue(1)') step class ""CELLazyCallStep""
```
"
Class {
	#name : 'CELLazyCallStep',
	#superclass : 'CELCallStep',
	#category : 'CEL-Evaluation',
	#package : 'CEL',
	#tag : 'Evaluation'
}

{ #category : 'evaluating' }
CELLazyCallStep >> strictStepWith: aValue [
	"The program can add its own function of the same name, which gets values. The first one is known already."

	| first |
	first := CELConstantStep new
		         value: aValue;
		         yourself.
	^ CELCallStep new
		  setName: name arguments: { first } , arguments allButFirst overloads: (overloads reject: [ :each | each isLazy ]);
		  position: position;
		  yourself
]

{ #category : 'evaluating' }
CELLazyCallStep >> valueIn: aRun [
	"The function is `a.or(b)` or `a.orValue(b)`. An argument that was not needed cannot give an error."

	| target overload value |
	target := arguments first valueIn: aRun.
	target isCELValue ifFalse: [ ^ target ].
	overload := overloads
		            detect: [ :each | each parameterTypes first accepts: target celType ]
		            ifNone: [ ^ self noOverloadOf: name for: { target } ].
	overload isLazy ifFalse: [ ^ (self strictStepWith: target) valueIn: aRun ].
	value := overload
		         valueWithArguments: {
				         target.
				         [ arguments last valueIn: aRun ] }
		         in: aRun.
	^ value isCELValue
		  ifTrue: [ value ]
		  ifFalse: [ value atPosition: position ]
]
