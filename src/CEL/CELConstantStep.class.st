"
I answer always the same.
"
Class {
	#name : 'CELConstantStep',
	#superclass : 'CELStep',
	#instVars : [
		'value'
	],
	#category : 'CEL-Evaluation',
	#package : 'CEL',
	#tag : 'Evaluation'
}

{ #category : 'testing' }
CELConstantStep >> isBoundIn: aRun [

	^ true
]

{ #category : 'testing' }
CELConstantStep >> isConstant [

	^ true
]

{ #category : 'accessing' }
CELConstantStep >> value [

	^ value
]

{ #category : 'accessing' }
CELConstantStep >> value: anObject [

	value := anObject
]

{ #category : 'evaluating' }
CELConstantStep >> valueIn: aRun [

	^ value
]
