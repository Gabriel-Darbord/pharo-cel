"
I make a list. An optional element that has no value is left out.

```smalltalk
(CELEnvironment extended compile: '[1, 1 + 1]') step class ""CELListStep""
```
"
Class {
	#name : 'CELListStep',
	#superclass : 'CELStep',
	#instVars : [
		'elements',
		'optionalIndexes'
	],
	#category : 'CEL-Evaluation',
	#package : 'CEL',
	#tag : 'Evaluation'
}

{ #category : 'accessing' }
CELListStep >> elements [

	^ elements
]

{ #category : 'accessing' }
CELListStep >> elements: anObject [

	elements := anObject
]

{ #category : 'accessing' }
CELListStep >> optionalIndexes [

	^ optionalIndexes
]

{ #category : 'accessing' }
CELListStep >> optionalIndexes: anObject [

	optionalIndexes := anObject
]

{ #category : 'private' }
CELListStep >> optionalValueIn: aRun [

	| values |
	values := OrderedCollection new.
	elements withIndexDo: [ :element :index |
			| value |
			value := element valueIn: aRun.
			value isCELValue ifFalse: [ ^ value ].
			(optionalIndexes includes: index)
				ifFalse: [ values add: value ]
				ifTrue: [
						value celType == CELType optional ifFalse: [ ^ self noOverloadOf: '[?]' for: { value } ].
						value ifPresent: [ :present | values add: present ] ifNone: [  ] ] ].
	^ values asArray
]

{ #category : 'evaluating' }
CELListStep >> valueIn: aRun [

	| values |
	aRun spend: 10.
	optionalIndexes ifNotEmpty: [ ^ self optionalValueIn: aRun ].
	values := Array new: elements size.
	1 to: elements size do: [ :index |
			| value |
			value := (elements at: index) valueIn: aRun.
			value isCELValue ifFalse: [ ^ value ].
			values at: index put: value ].
	^ values
]
