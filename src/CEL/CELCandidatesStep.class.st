"
I read a name such as `a.b.c` in a rule whose types were not checked. It can be the variable `a.b.c`, or a field of `a.b`, or a field of a field of `a`. I take the longest one that has a value.

```smalltalk
(CELEnvironment new
	 variable: 'a.b' type: 'int';
	 variable: 'a' type: 'dyn';
	 compileUnchecked: 'a.b') valueWith: { 'a' -> { 'b' -> 2 } asDictionary. 'a.b' -> 1 } ""1""
```
"
Class {
	#name : 'CELCandidatesStep',
	#superclass : 'CELStep',
	#instVars : [
		'roots',
		'steps'
	],
	#category : 'CEL-Evaluation',
	#package : 'CEL',
	#tag : 'Evaluation'
}

{ #category : 'accessing' }
CELCandidatesStep >> roots [

	^ roots
]

{ #category : 'accessing' }
CELCandidatesStep >> roots: anObject [

	roots := anObject
]

{ #category : 'accessing' }
CELCandidatesStep >> steps [

	^ steps
]

{ #category : 'accessing' }
CELCandidatesStep >> steps: anObject [

	steps := anObject
]

{ #category : 'evaluating' }
CELCandidatesStep >> valueIn: aRun [

	1 to: roots size do: [ :index | ((roots at: index) isBoundIn: aRun) ifTrue: [ ^ (steps at: index) valueIn: aRun ] ].
	^ steps first valueIn: aRun
]
