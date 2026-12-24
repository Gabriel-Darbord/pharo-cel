"
I run validation rules of the documentation of Kubernetes over the objects of its examples. The directory conformance/kubernetes has them, with the answers of cel-go.

A policy of Kubernetes can give names to parts of its rules. Here they are rules too, and their values are in the map `variables`.
"
Class {
	#name : 'CELKubernetesTest',
	#superclass : 'TestCase',
	#instVars : [
		'objects',
		'rules'
	],
	#category : 'CEL-Tests-Conformance',
	#package : 'CEL-Tests',
	#tag : 'Conformance'
}

{ #category : 'private' }
CELKubernetesTest >> answersDo: aBlock [
	"The block gets a compiled rule, the values of its variables, and the case with the expected answer."

	| environment |
	environment := self environment.
	rules do: [ :rule |
			| compiled |
			compiled := environment compile: (rule at: 'expression').
			(rule at: 'cases') do: [ :case |
					| bindings |
					bindings := self bindingsOf: case variables: (rule at: 'variables' ifAbsent: [ #(  ) ]) in: environment.
					aBlock value: compiled value: bindings value: case ] ]
]

{ #category : 'private' }
CELKubernetesTest >> bindingsOf: aCase variables: variables in: anEnvironment [
	"A part that has a name can use the parts before it. One that fails has no value, and only a rule that needs it fails too."

	| bindings values |
	bindings := (aCase at: 'objects') collect: [ :name | objects at: name ].
	values := Dictionary new.
	bindings at: 'variables' put: values.
	variables do: [ :each |
			| result |
			result := (anEnvironment compile: (each at: 'expression')) resultWith: bindings.
			result isCELValue ifTrue: [ values at: (each at: 'name') put: result ] ].
	^ bindings
]

{ #category : 'private' }
CELKubernetesTest >> describe: aResult [

	^ aResult isCELValue
		  ifTrue: [ aResult ]
		  ifFalse: [ aResult kind ]
]

{ #category : 'private' }
CELKubernetesTest >> environment [
	"The names that the pages of Kubernetes use. Their objects are JSON, so nothing is known about them."

	| environment |
	environment := CELEnvironment extended.
	#( 'object' 'oldObject' 'params' 'namespaceObject' 'request' 'variables' 'self' 'oldSelf' 'claims' 'user' ) do: [ :name |
		environment variable: name type: 'dyn' ].
	^ environment
]

{ #category : 'private' }
CELKubernetesTest >> expectedIn: aCase [

	^ aCase
		  at: 'value'
		  ifPresent: [ :value | CELConformanceValues valueFrom: value ]
		  ifAbsent: [ CELComparedCase new kindOf: (aCase at: 'error') ]
]

{ #category : 'private' }
CELKubernetesTest >> read: aName [

	^ (CELRepository fileNamed: 'conformance/kubernetes/' , aName , '.json') readStreamDo: [ :stream | STONJSON fromStream: stream ]
]

{ #category : 'running' }
CELKubernetesTest >> setUp [

	super setUp.
	objects := self read: 'objects'.
	rules := self read: 'rules'
]

{ #category : 'tests' }
CELKubernetesTest >> testEveryRuleIsCheap [

	self answersDo: [ :rule :bindings :case | self assert: (rule evaluateWith: bindings) cost < 1000 ]
]

{ #category : 'tests' }
CELKubernetesTest >> testRulesAnswerAsCelGo [

	self answersDo: [ :rule :bindings :case |
		self assert: rule source -> (self describe: (rule resultWith: bindings)) equals: rule source -> (self expectedIn: case) ]
]
