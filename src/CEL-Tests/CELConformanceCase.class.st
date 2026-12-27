"
I am one test of the official suite. I run its expression and say what differs from what the test wants.

```smalltalk
| case |
case := (CELConformanceSuite new casesOf: 'basic') first.
case expression. ""'0'""
case problem ""nil""
```
"
Class {
	#name : 'CELConformanceCase',
	#superclass : 'Object',
	#instVars : [
		'path',
		'json'
	],
	#category : 'CEL-Tests-Conformance',
	#package : 'CEL-Tests',
	#tag : 'Conformance'
}

{ #category : 'instance creation' }
CELConformanceCase class >> path: aString json: aDictionary [

	^ self new setPath: aString json: aDictionary
]

{ #category : 'private' }
CELConformanceCase >> bindings [

	^ (json at: 'bindings' ifAbsent: [ Dictionary new ]) collect: [ :each | CELConformanceValues valueFrom: (each at: 'value') ]
]

{ #category : 'private' }
CELConformanceCase >> compiledIn: anEnvironment [

	^ (self optionNamed: 'disable_check')
		  ifTrue: [ anEnvironment compileUnchecked: self expression ]
		  ifFalse: [ anEnvironment compile: self expression ]
]

{ #category : 'private' }
CELConformanceCase >> declare: aDictionary in: anEnvironment [

	aDictionary at: 'ident' ifPresent: [ :ident |
		anEnvironment variable: (aDictionary at: 'name') type: (CELConformanceValues typeFrom: (ident at: 'type') in: anEnvironment) ].
	aDictionary at: 'function' ifPresent: [ :function |
			anEnvironment addFunction:
				(CELFunction named: (aDictionary at: 'name') overloads: ((function at: 'overloads') collect: [ :each |
							  CELOverload
								  named: (aDictionary at: 'name')
								  parameters: ((each at: 'params') collect: [ :type | CELConformanceValues typeFrom: type in: anEnvironment ] as: Array)
								  result: (CELConformanceValues typeFrom: (each at: 'result_type') in: anEnvironment) ])) ]
]

{ #category : 'private' }
CELConformanceCase >> environment [
	"Every case gets the messages of the suite, also if it does not use them."

	| environment |
	environment := CELEnvironment extended.
	environment
		container: (json at: 'container' ifAbsent: [ '' ]);
		schema: CELSchemaFixture testAllTypes schema.
	(self optionNamed: 'disable_macros') ifTrue: [ environment removeMacros ].
	(json at: 'type_env' ifAbsent: [ #(  ) ]) do: [ :each | self declare: each in: environment ].
	^ environment
]

{ #category : 'running' }
CELConformanceCase >> estimateProblem [
	"Answer nil, or a text if I run and cost more than was estimated. The sizes of my values are promised to the environment."

	| environment bindings meter rule run value |
	environment := self environment.
	bindings := self bindings collect: [ :each |
			            | conversion |
			            conversion := environment runWith: Dictionary new.
			            (each asCELValueIn: conversion) asPharoValueIn: conversion ].
	meter := CELSizeMeter new.
	meter measure: bindings.
	meter sizes keysAndValuesDo: [ :each :size | environment sizeOf: each atMost: size ].
	rule := [ self compiledIn: environment ]
		        on: CELCompilationError
		        do: [ ^ nil ].
	run := environment runWith: bindings.
	value := [ (rule celValueIn: run) asPharoValueIn: run ]
		         on: CELInterruption
		         do: [ ^ nil ].
	^ (value isCELValue and: [ run spent > rule estimatedCost largest ]) ifTrue: [
			  'costs {1}, and the estimate was {2}' format: {
					  run spent.
					  rule estimatedCost } ]
]

{ #category : 'private' }
CELConformanceCase >> expectedValue [
	"A test that says nothing wants true."

	json at: 'value' ifPresent: [ :value | ^ CELConformanceValues valueFrom: value ].
	json at: 'typed_result' ifPresent: [ :typed | ^ CELConformanceValues valueFrom: (typed at: 'result') ].
	^ true
]

{ #category : 'accessing' }
CELConformanceCase >> expression [

	^ json at: 'expr'
]

{ #category : 'accessing' }
CELConformanceCase >> json [

	^ json
]

{ #category : 'private' }
CELConformanceCase >> optionNamed: aName [

	^ json at: aName ifAbsent: [ false ]
]

{ #category : 'running' }
CELConformanceCase >> outcome [

	| rule |
	rule := self compiledIn: self environment.
	^ self outcomeOf: rule in: (rule environment runWith: self bindings)
]

{ #category : 'private' }
CELConformanceCase >> outcomeOf: aRule in: aRun [
	"Answer a value of CEL, a CELFailure or a CELUnknown."

	^ [ aRule celValueIn: aRun ]
		  on: CELInterruption
		  do: [ :interruption | interruption result ]
]

{ #category : 'accessing' }
CELConformanceCase >> path [
	"My file, section and name."

	^ path
]

{ #category : 'printing' }
CELConformanceCase >> printOn: aStream [

	super printOn: aStream.
	aStream << '(' << path << ': ' << self expression << ')'
]

{ #category : 'running' }
CELConformanceCase >> problem [
	"Answer nil if I pass, or a text. An error of the types is an error too, for a test that wants one."

	| rule run value |
	rule := [ self compiledIn: self environment ]
		        on: CELSyntaxError , CELTypeError
		        do: [ :error |
				        ^ self wantsError
					          ifTrue: [ nil ]
					          ifFalse: [ 'does not compile: ' , error messageText ] ].
	json at: 'typed_result' ifPresent: [ :typed |
			| type |
			type := CELConformanceValues typeFrom: (typed at: 'deduced_type') in: rule environment.
			rule type = type ifFalse: [
					^ 'has the type {1} instead of {2}' format: {
							  rule type.
							  type } ] ].
	(self optionNamed: 'check_only') ifTrue: [ ^ nil ].
	run := rule environment runWith: self bindings.
	value := self outcomeOf: rule in: run.
	self wantsError ifTrue: [
			^ value isCELValue
				  ifTrue: [ 'gives {1} instead of an error' format: { value printString } ]
				  ifFalse: [ nil ] ].
	value isCELValue ifFalse: [ ^ 'gives ' , value printString ].
	^ (CELConformanceValues is: value sameAs: self expectedValue in: run)
		  ifTrue: [ nil ]
		  ifFalse: [
				  'gives {1} instead of {2}' format: {
						  (value asPharoValueIn: run) printString.
						  self expectedValue printString } ]
]

{ #category : 'running' }
CELConformanceCase >> refusal [
	"Answer the text of the error if I cannot be compiled, or nil."

	^ [
		  self compiledIn: self environment.
		  nil ]
		  on: CELCompilationError
		  do: [ :error | error messageText ]
]

{ #category : 'initialization' }
CELConformanceCase >> setPath: aString json: aDictionary [

	path := aString.
	json := aDictionary
]

{ #category : 'testing' }
CELConformanceCase >> wantsError [

	^ json includesKey: 'eval_error'
]
