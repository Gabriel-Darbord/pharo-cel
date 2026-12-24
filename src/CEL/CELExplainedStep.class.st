"
I do what another step does, and tell a CELExplainedRun what came out of it.

```smalltalk
((CELExplainedPlanner for: CELEnvironment new) visit: (CELParser parse: '1 + 1')) class ""CELExplainedStep""
```
"
Class {
	#name : 'CELExplainedStep',
	#superclass : 'CELStep',
	#instVars : [
		'node',
		'step'
	],
	#category : 'CEL-Explanation',
	#package : 'CEL',
	#tag : 'Explanation'
}

{ #category : 'instance creation' }
CELExplainedStep class >> for: aNode step: aStep [

	^ self new
		  position: aNode position;
		  setNode: aNode step: aStep;
		  yourself
]

{ #category : 'initialization' }
CELExplainedStep >> setNode: aNode step: aStep [

	node := aNode.
	step := aStep
]

{ #category : 'evaluating' }
CELExplainedStep >> valueIn: aRun [

	^ aRun evaluate: step for: node
]
