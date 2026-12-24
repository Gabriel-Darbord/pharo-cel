"
I make the steps of a rule that is explained: around the step of each node, except for a literal, there is a CELExplainedStep.

```smalltalk
((CELExplainedPlanner for: CELEnvironment new) visit: (CELParser parse: '1 + 1')) class ""CELExplainedStep""
```
"
Class {
	#name : 'CELExplainedPlanner',
	#superclass : 'CELPlanner',
	#category : 'CEL-Explanation',
	#package : 'CEL',
	#tag : 'Explanation'
}

{ #category : 'visiting' }
CELExplainedPlanner >> visit: aNode [

	^ aNode explainedStep: (super visit: aNode)
]

{ #category : 'visiting' }
CELExplainedPlanner >> visitRule: aNode [
	"Answer the step for a whole rule. There is always something to tell about it, also when it is only a literal."

	^ CELExplainedStep for: aNode step: (aNode acceptVisitor: self)
]
