"
I am one evaluation of a rule: what it gave and what it cost.

```smalltalk
evaluation := (CELEnvironment new compile: '[1, 2, 3].exists(x, x > 2)') evaluateWith: {  }.
evaluation value. ""true""
evaluation cost ""19""
```
"
Class {
	#name : 'CELEvaluation',
	#superclass : 'Object',
	#instVars : [
		'rule',
		'result',
		'cost'
	],
	#category : 'CEL-Evaluation',
	#package : 'CEL',
	#tag : 'Evaluation'
}

{ #category : 'instance creation' }
CELEvaluation class >> rule: aRule result: anObject cost: aNumber [

	^ self new setRule: aRule result: anObject cost: aNumber
]

{ #category : 'accessing' }
CELEvaluation >> cost [
	"What the evaluation cost. It can be compared with the limit, and with CELRule>>#estimatedCost."

	^ cost
]

{ #category : 'accessing' }
CELEvaluation >> result [
	"The value of the rule as an object of Pharo, or the CELFailure or the CELUnknown."

	^ result
]

{ #category : 'accessing' }
CELEvaluation >> rule [

	^ rule
]

{ #category : 'initialization' }
CELEvaluation >> setRule: aRule result: anObject cost: aNumber [

	rule := aRule.
	result := anObject.
	cost := aNumber
]

{ #category : 'evaluating' }
CELEvaluation >> value [
	"As CELRule>>#valueWith:: signal an error if there is no value."

	^ result celPharoValue
]
