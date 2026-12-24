"
I am a name whose value the program gives each time it runs a rule.

```smalltalk
(CELEnvironment new variable: 'x' type: 'int'; compile: 'x + 1') valueWith: { 'x' -> 2 } ""3""
```
"
Class {
	#name : 'CELVariable',
	#superclass : 'CELDeclaration',
	#category : 'CEL-Evaluation',
	#package : 'CEL',
	#tag : 'Evaluation'
}

{ #category : 'estimating' }
CELVariable >> cost [

	^ 1
]

{ #category : 'planning' }
CELVariable >> stepIn: aPlanner [

	^ CELVariableStep new
		  variable: self;
		  index: (aPlanner indexOfVariable: self);
		  yourself
]
