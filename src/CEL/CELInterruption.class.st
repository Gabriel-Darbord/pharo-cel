"
I stop a rule at once, wherever it is. No operator of the rule can hide me, as `||` hides an error. My result is the CELFailure or the CELUnknown that the rule gives.
"
Class {
	#name : 'CELInterruption',
	#superclass : 'CELException',
	#instVars : [
		'result'
	],
	#category : 'CEL-Errors',
	#package : 'CEL',
	#tag : 'Errors'
}

{ #category : 'accessing' }
CELInterruption >> result [

	^ result
]

{ #category : 'accessing' }
CELInterruption >> result: anObject [

	result := anObject
]
