"
I answer the value of a variable that `cel.bind` made. I compute it when it is first needed, and once for each evaluation of the body.
"
Class {
	#name : 'CELLazyStep',
	#superclass : 'CELStep',
	#instVars : [
		'index',
		'value'
	],
	#category : 'CEL-Evaluation',
	#package : 'CEL',
	#tag : 'Evaluation'
}

{ #category : 'accessing' }
CELLazyStep >> index [

	^ index
]

{ #category : 'accessing' }
CELLazyStep >> index: anObject [

	index := anObject
]

{ #category : 'accessing' }
CELLazyStep >> value [

	^ value
]

{ #category : 'accessing' }
CELLazyStep >> value: anObject [

	value := anObject
]

{ #category : 'evaluating' }
CELLazyStep >> valueIn: aRun [

	| result |
	aRun spend: 1.
	result := aRun localAt: index.
	result == aRun ifTrue: [
			result := value valueIn: aRun.
			aRun localAt: index put: result ].
	^ result
]
