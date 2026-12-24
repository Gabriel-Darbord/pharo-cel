"
I make a map. An optional entry that has no value is left out.

```smalltalk
(CELEnvironment extended compile: '{""a"": 1 + 1}') step keys size ""1""
```
"
Class {
	#name : 'CELMapStep',
	#superclass : 'CELStep',
	#instVars : [
		'keys',
		'values',
		'optionalIndexes'
	],
	#category : 'CEL-Evaluation',
	#package : 'CEL',
	#tag : 'Evaluation'
}

{ #category : 'accessing' }
CELMapStep >> keys [

	^ keys
]

{ #category : 'accessing' }
CELMapStep >> keys: anObject [

	keys := anObject
]

{ #category : 'accessing' }
CELMapStep >> optionalIndexes [

	^ optionalIndexes
]

{ #category : 'accessing' }
CELMapStep >> optionalIndexes: anObject [

	optionalIndexes := anObject
]

{ #category : 'evaluating' }
CELMapStep >> valueIn: aRun [

	| mapKeys mapValues unknown |
	aRun spend: 30.
	mapKeys := OrderedCollection new: keys size.
	mapValues := OrderedCollection new: keys size.
	1 to: keys size do: [ :index |
			| key value |
			key := (keys at: index) valueIn: aRun.
			key isCELValue ifFalse: [
					key isFailure ifTrue: [ ^ key ].
					unknown := self unknownOf: key with: unknown ].
			value := (values at: index) valueIn: aRun.
			value isCELValue
				ifFalse: [
						value isFailure ifTrue: [ ^ value ].
						unknown := self unknownOf: value with: unknown ]
				ifTrue: [
						(optionalIndexes includes: index)
							ifFalse: [
									mapKeys add: key.
									mapValues add: value ]
							ifTrue: [
									value celType == CELType optional ifFalse: [ ^ self noOverloadOf: '{?}' for: { value } ].
									value
										ifPresent: [ :present |
												mapKeys add: key.
												mapValues add: present ]
										ifNone: [ ] ] ] ].
	^ unknown ifNil: [ self mapWithKeys: mapKeys asArray values: mapValues asArray in: aRun ]
]

{ #category : 'accessing' }
CELMapStep >> values [

	^ values
]

{ #category : 'accessing' }
CELMapStep >> values: anObject [

	values := anObject
]
