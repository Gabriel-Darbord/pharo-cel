"
I am `optMap` or `optFlatMap`: I evaluate the body only when the target has a value.

```smalltalk
(CELEnvironment extended compile: 'optional.of(1).optMap(x, x + 1)') step class ""CELOptionalMapStep""
```
"
Class {
	#name : 'CELOptionalMapStep',
	#superclass : 'CELStep',
	#instVars : [
		'target',
		'index',
		'body',
		'isFlat'
	],
	#category : 'CEL-Evaluation',
	#package : 'CEL',
	#tag : 'Evaluation'
}

{ #category : 'accessing' }
CELOptionalMapStep >> body [

	^ body
]

{ #category : 'accessing' }
CELOptionalMapStep >> body: anObject [

	body := anObject
]

{ #category : 'accessing' }
CELOptionalMapStep >> index [

	^ index
]

{ #category : 'accessing' }
CELOptionalMapStep >> index: anObject [

	index := anObject
]

{ #category : 'accessing' }
CELOptionalMapStep >> isFlat [

	^ isFlat
]

{ #category : 'accessing' }
CELOptionalMapStep >> isFlat: anObject [

	isFlat := anObject
]

{ #category : 'accessing' }
CELOptionalMapStep >> target [

	^ target
]

{ #category : 'accessing' }
CELOptionalMapStep >> target: anObject [

	target := anObject
]

{ #category : 'evaluating' }
CELOptionalMapStep >> valueIn: aRun [

	| value |
	value := target valueIn: aRun.
	value isCELValue ifFalse: [ ^ value ].
	aRun spend: 1.
	value celType == CELType optional ifFalse: [ ^ self noOverloadOf: 'optMap' for: { value } ].
	value ifPresent: [ :present | aRun localAt: index put: present ] ifNone: [ ^ value ].
	value := body valueIn: aRun.
	value isCELValue ifFalse: [ ^ value ].
	isFlat ifFalse: [ ^ CELOptional with: value ].
	^ value celType == CELType optional
		  ifTrue: [ value ]
		  ifFalse: [ self noOverloadOf: 'optFlatMap' for: { value } ]
]
