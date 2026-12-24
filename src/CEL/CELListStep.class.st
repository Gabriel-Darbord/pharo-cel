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

	| values unknown |
	values := OrderedCollection new.
	elements withIndexDo: [ :element :index |
			| value |
			value := element valueIn: aRun.
			value isCELValue
				ifFalse: [
						value isFailure ifTrue: [ ^ value ].
						unknown := self unknownOf: value with: unknown ]
				ifTrue: [
						(optionalIndexes includes: index)
							ifFalse: [ values add: value ]
							ifTrue: [
									value celType == CELType optional ifFalse: [ ^ self noOverloadOf: '[?]' for: { value } ].
									value ifPresent: [ :present | values add: present ] ifNone: [ ] ] ] ].
	^ unknown ifNil: [ values asArray ]
]

{ #category : 'evaluating' }
CELListStep >> valueIn: aRun [

	| values unknown |
	aRun spend: 10.
	optionalIndexes ifNotEmpty: [ ^ self optionalValueIn: aRun ].
	values := Array new: elements size.
	1 to: elements size do: [ :index |
			| value |
			value := (elements at: index) valueIn: aRun.
			value isCELValue ifFalse: [
					value isFailure ifTrue: [ ^ value ].
					unknown := self unknownOf: value with: unknown ].
			values at: index put: value ].
	^ unknown ifNil: [ values ]
]
