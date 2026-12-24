"
I am signalled when a rule needs more than it may: it costs more than the limit of its environment. No operator of a rule can hide me.
"
Class {
	#name : 'CELLimitExceeded',
	#superclass : 'CELInterruption',
	#instVars : [
		'limit'
	],
	#category : 'CEL-Errors',
	#package : 'CEL',
	#tag : 'Errors'
}

{ #category : 'accessing' }
CELLimitExceeded >> failure: aFailure [

	result := aFailure
]

{ #category : 'accessing' }
CELLimitExceeded >> limit [

	^ limit
]

{ #category : 'accessing' }
CELLimitExceeded >> limit: anObject [

	limit := anObject
]
