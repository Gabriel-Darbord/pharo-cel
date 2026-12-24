"
I am `map` or `filter`: I make a list.

```smalltalk
(CELEnvironment extended compile: '[1, 2, 3].map(x, x * x)') step class ""CELCollectStep""
```
"
Class {
	#name : 'CELCollectStep',
	#superclass : 'CELComprehensionStep',
	#instVars : [
		'filter',
		'transform'
	],
	#category : 'CEL-Evaluation',
	#package : 'CEL',
	#tag : 'Evaluation'
}

{ #category : 'accessing' }
CELCollectStep >> filter [

	^ filter
]

{ #category : 'accessing' }
CELCollectStep >> filter: anObject [

	filter := anObject
]

{ #category : 'accessing' }
CELCollectStep >> transform [

	^ transform
]

{ #category : 'accessing' }
CELCollectStep >> transform: anObject [

	transform := anObject
]

{ #category : 'private' }
CELCollectStep >> valueOver: elements of: aValue in: aRun [

	| values |
	values := OrderedCollection new.
	1 to: elements size do: [ :index |
			| value |
			self bindElement: index of: elements from: aValue in: aRun.
			value := filter
				         ifNil: [ true ]
				         ifNotNil: [ filter valueIn: aRun ].
			value == true
				ifTrue: [
						value := transform
							         ifNil: [ aRun localAt: (secondIndex ifNil: [ firstIndex ]) ]
							         ifNotNil: [ transform valueIn: aRun ].
						value isCELValue ifFalse: [ ^ value ].
						values add: value ]
				ifFalse: [
						value == false ifFalse: [
								^ value isCELValue
									  ifTrue: [ self noOverloadOf: 'filter' for: { value } ]
									  ifFalse: [ value ] ] ] ].
	^ values asArray
]
