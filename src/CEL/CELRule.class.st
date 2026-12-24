"
I am an expression that is ready to run, as often as needed, with other values each time. An environment makes me.

```smalltalk
rule := CELEnvironment new
	        variable: 'x' type: 'int';
	        compile: '10 / x'.
rule type. ""int""
rule valueWith: { 'x' -> 5 }. ""2""
(rule resultWith: { 'x' -> 0 }) kind. ""#divisionByZero""
rule valueWith: { 'x' -> 0 } ""CELEvaluationError: Division by zero""
```

I keep nothing from one evaluation to the next, so several processes can use me at the same time.
"
Class {
	#name : 'CELRule',
	#superclass : 'Object',
	#instVars : [
		'source',
		'environment',
		'node',
		'step',
		'globalCount',
		'localCount',
		'regexes',
		'estimator'
	],
	#category : 'CEL-Evaluation',
	#package : 'CEL',
	#tag : 'Evaluation'
}

{ #category : 'instance creation' }
CELRule class >> source: aString node: aNode environment: anEnvironment [

	^ self new setSource: aString node: aNode environment: anEnvironment
]

{ #category : 'evaluating' }
CELRule >> celValueIn: aRun [
	"Answer the value as rules see it."

	aRun globals: globalCount locals: localCount regexes: regexes.
	^ step valueIn: aRun
]

{ #category : 'accessing' }
CELRule >> environment [

	^ environment
]

{ #category : 'estimating' }
CELRule >> estimatedCost [
	"Answer a CELRange for what one evaluation costs, before it runs. Nothing is known about a rule whose types were not checked.

	The smallest number holds if no part of the rule fails. The largest number holds for values that are not larger than the environment says: see CELEnvironment>>#sizeOf:atMost:. There are three exceptions. A search for all matches of a pattern such as `a(.*b)?`, which reads the rest of the text again after each match, can cost more. And so can a set that the program gives where the type is `dyn`, because it becomes a list each time. The third one is a map whose keys have the same hash in Pharo, when it becomes a dictionary."

	^ node type ifNil: [ CELRange any ] ifNotNil: [ self estimator cost ]
]

{ #category : 'estimating' }
CELRule >> estimator [
	"Answer a CELCostEstimator that knows the cost of each of my nodes."

	^ estimator ifNil: [
			  | new |
			  new := CELCostEstimator sizes: environment sizes.
			  new estimate: node.
			  estimator := new ]
]

{ #category : 'evaluating' }
CELRule >> evaluateWith: aDictionary [
	"As #resultWith:, but answer a CELEvaluation, which also knows what the evaluation cost."

	| run |
	run := environment runWith: aDictionary asDictionary.
	^ CELEvaluation rule: self result: (self pharoResultOf: [ self celValueIn: run ] in: run) cost: run spent
]

{ #category : 'evaluating' }
CELRule >> explainWith: aDictionary [
	"Answer a CELExplanation, which says why I give my value. This takes longer than #valueWith:, so use it for the few evaluations that somebody asks about."

	| planner explained run result |
	planner := CELExplainedPlanner for: environment.
	explained := planner visitRule: node.
	run := CELExplainedRun of: environment bindings: aDictionary asDictionary limit: environment limit.
	run globals: planner globalCount locals: planner localCount regexes: regexes.
	result := self pharoResultOf: [ explained valueIn: run ] in: run.
	run part describeIn: environment.
	^ CELExplanation rule: self result: result cost: run spent part: run part
]

{ #category : 'accessing' }
CELRule >> globalCount [

	^ globalCount
]

{ #category : 'accessing' }
CELRule >> localCount [

	^ localCount
]

{ #category : 'accessing' }
CELRule >> node [

	^ node
]

{ #category : 'private' }
CELRule >> pharoResultOf: aBlock in: aRun [

	^ [ aBlock value asPharoValueIn: aRun ]
		  on: CELInterruption
		  do: [ :interruption | interruption result ]
]

{ #category : 'printing' }
CELRule >> printOn: aStream [

	super printOn: aStream.
	aStream
		<< '(';
		<< (source contractTo: 100);
		<< ')'
]

{ #category : 'evaluating' }
CELRule >> resultWith: aDictionary [
	"As #valueWith:, but answer the CELFailure or the CELUnknown instead of signaling an error."

	| run |
	run := environment runWith: aDictionary asDictionary.
	^ self pharoResultOf: [ self celValueIn: run ] in: run
]

{ #category : 'initialization' }
CELRule >> setSource: aString node: aNode environment: anEnvironment [

	| planner |
	source := aString.
	node := aNode.
	environment := anEnvironment.
	regexes := CELRegexCache new.
	planner := CELPlanner for: anEnvironment.
	step := planner visit: aNode.
	globalCount := planner globalCount.
	localCount := planner localCount
]

{ #category : 'accessing' }
CELRule >> source [

	^ source
]

{ #category : 'accessing' }
CELRule >> step [

	^ step
]

{ #category : 'accessing' }
CELRule >> type [
	"The type of my value. It is `dyn` if my types were not checked."

	^ node type ifNil: [ CELType dyn ]
]

{ #category : 'evaluating' }
CELRule >> valueWith: aDictionary [
	"Answer my value as an object of Pharo. Signal a CELEvaluationError if I give an error, a CELUnknownError if something I need is not known, and a CELLimitExceeded if I cost too much. The argument gives the values of the variables. An array of associations is as good as a dictionary."

	^ (self resultWith: aDictionary) celPharoValue
]
