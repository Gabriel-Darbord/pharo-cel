"
I read a field of an object of the program, when the types were checked. I know the field already, and look it up only for an object of a subclass that is declared too.
"
Class {
	#name : 'CELObjectFieldStep',
	#superclass : 'CELFieldStep',
	#instVars : [
		'type',
		'declaredField'
	],
	#category : 'CEL-Evaluation',
	#package : 'CEL',
	#tag : 'Evaluation'
}

{ #category : 'private' }
CELObjectFieldStep >> read: aValue in: aRun [

	^ aValue celType == type
		  ifTrue: [ declaredField valueOf: aValue object in: aRun ]
		  ifFalse: [ super read: aValue in: aRun ]
]

{ #category : 'accessing' }
CELObjectFieldStep >> type: anObjectType [

	type := anObjectType.
	declaredField := anObjectType fieldNamed: field
]
