"
I am a name whose value is always the same, such as the name of a type.
"
Class {
	#name : 'CELConstant',
	#superclass : 'CELDeclaration',
	#instVars : [
		'value'
	],
	#category : 'CEL-Evaluation',
	#package : 'CEL',
	#tag : 'Evaluation'
}

{ #category : 'instance creation' }
CELConstant class >> named: aString type: aType value: anObject [

	^ (self named: aString type: aType) setValue: anObject
]

{ #category : 'initialization' }
CELConstant >> setValue: anObject [

	value := anObject
]

{ #category : 'planning' }
CELConstant >> stepIn: aPlanner [

	^ CELConstantStep new
		  value: value;
		  yourself
]

{ #category : 'accessing' }
CELConstant >> value [

	^ value
]
