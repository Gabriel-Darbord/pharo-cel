"
I answer the value of a variable of a macro.
"
Class {
	#name : 'CELLocalStep',
	#superclass : 'CELStep',
	#instVars : [
		'index'
	],
	#category : 'CEL-Evaluation',
	#package : 'CEL',
	#tag : 'Evaluation'
}

{ #category : 'accessing' }
CELLocalStep >> index [

	^ index
]

{ #category : 'accessing' }
CELLocalStep >> index: anObject [

	index := anObject
]

{ #category : 'evaluating' }
CELLocalStep >> valueIn: aRun [

	aRun spend: 1.
	^ aRun localAt: index
]
