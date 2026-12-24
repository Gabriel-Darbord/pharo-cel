"
I am a name that a rule can use, with its type.
"
Class {
	#name : 'CELDeclaration',
	#superclass : 'Object',
	#instVars : [
		'name',
		'type'
	],
	#category : 'CEL-Evaluation',
	#package : 'CEL',
	#tag : 'Evaluation'
}

{ #category : 'instance creation' }
CELDeclaration class >> named: aString type: aType [

	^ self new setName: aString type: aType
]

{ #category : 'accessing' }
CELDeclaration >> name [

	^ name
]

{ #category : 'printing' }
CELDeclaration >> printOn: aStream [

	aStream
		<< name;
		<< ': ';
		print: type
]

{ #category : 'initialization' }
CELDeclaration >> setName: aString type: aType [

	name := aString.
	type := aType
]

{ #category : 'planning' }
CELDeclaration >> stepIn: aPlanner [
	"Answer a step that gives my value."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
CELDeclaration >> type [

	^ type
]
