"
I am the run of a rule that is explained. I keep a CELPart for each part that explains the result.

```smalltalk
((CELEnvironment new compile: '[1, 2].all(x, x < 2)') explainWith: {  }) part parts last source ""'x < 2'""
```
"
Class {
	#name : 'CELExplainedRun',
	#superclass : 'CELRun',
	#instVars : [
		'part'
	],
	#category : 'CEL-Explanation',
	#package : 'CEL',
	#tag : 'Explanation'
}

{ #category : 'evaluating' }
CELExplainedRun >> evaluate: aStep for: aNode [

	| outer |
	outer := part.
	part := CELPart on: aNode.
	^ [ self finish: (aStep valueIn: self) in: outer ]
		  on: CELInterruption
		  do: [ :interruption |
				  self finish: interruption result in: outer.
				  interruption pass ]
]

{ #category : 'private' }
CELExplainedRun >> finish: aValue in: anotherPart [
	"The first part has nothing around it, and stays."

	part finishWith: aValue.
	anotherPart ifNotNil: [
			anotherPart add: part.
			part := anotherPart ].
	^ aValue
]

{ #category : 'accessing' }
CELExplainedRun >> part [
	"The part for the whole rule, once it ran."

	^ part
]
