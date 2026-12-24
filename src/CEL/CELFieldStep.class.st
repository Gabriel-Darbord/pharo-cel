"
I read a field.
"
Class {
	#name : 'CELFieldStep',
	#superclass : 'CELStep',
	#instVars : [
		'operand',
		'field'
	],
	#category : 'CEL-Evaluation',
	#package : 'CEL',
	#tag : 'Evaluation'
}

{ #category : 'accessing' }
CELFieldStep >> field [

	^ field
]

{ #category : 'accessing' }
CELFieldStep >> field: anObject [

	field := anObject
]

{ #category : 'accessing' }
CELFieldStep >> operand [

	^ operand
]

{ #category : 'accessing' }
CELFieldStep >> operand: anObject [

	operand := anObject
]

{ #category : 'private' }
CELFieldStep >> read: aValue in: aRun [

	^ aValue celFieldAt: field in: aRun
]

{ #category : 'evaluating' }
CELFieldStep >> valueIn: aRun [

	| value |
	value := operand valueIn: aRun.
	value isCELValue ifFalse: [ ^ value ].
	aRun spend: 1.
	value := self read: value in: aRun.
	^ value isCELValue
		  ifTrue: [ value ]
		  ifFalse: [ value atPosition: position ]
]
