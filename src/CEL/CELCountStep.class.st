"
I am `exists_one`: I tell whether the condition holds exactly once. An error anywhere is my answer.

```smalltalk
(CELEnvironment extended compile: '[1, 2].exists_one(x, x > 1)') step class ""CELCountStep""
```
"
Class {
	#name : 'CELCountStep',
	#superclass : 'CELComprehensionStep',
	#instVars : [
		'condition'
	],
	#category : 'CEL-Evaluation',
	#package : 'CEL',
	#tag : 'Evaluation'
}

{ #category : 'accessing' }
CELCountStep >> condition [

	^ condition
]

{ #category : 'accessing' }
CELCountStep >> condition: anObject [

	condition := anObject
]

{ #category : 'private' }
CELCountStep >> valueOver: elements of: aValue in: aRun [

	| count unknown |
	count := 0.
	1 to: elements size do: [ :index |
			| value |
			self bindElement: index of: elements from: aValue in: aRun.
			value := condition valueIn: aRun.
			value == true
				ifTrue: [ count := count + 1 ]
				ifFalse: [
						value == false ifFalse: [
								value isCELValue ifTrue: [ ^ self noOverloadOf: 'exists_one' for: { value } ].
								value isFailure ifTrue: [ ^ value ].
								unknown := unknown ifNil: [ value ] ifNotNil: [ unknown mergedWith: value ] ] ] ].
	^ unknown ifNil: [ count = 1 ]
]
