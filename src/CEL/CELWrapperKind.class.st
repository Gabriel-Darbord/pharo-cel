"
I am a message such as `google.protobuf.Int32Value`. A rule sees the value in it, or null if the message is not there. So null is not the same as zero.
```smalltalk
environment := CELEnvironment new schema: CELProtobufSchema new.
kind := environment messageKindNamed: 'google.protobuf.Int32Value'.
kind type. ""int_wrapper""
kind default ""nil""
```
"
Class {
	#name : 'CELWrapperKind',
	#superclass : 'CELFieldKind',
	#instVars : [
		'scalar'
	],
	#category : 'CEL-Protobuf',
	#package : 'CEL',
	#tag : 'Protobuf'
}

{ #category : 'instance creation' }
CELWrapperKind class >> of: aScalarKind named: aMessageName [

	^ self new setScalar: aScalarKind type: (CELType fromString: aMessageName)
]

{ #category : 'accessing' }
CELWrapperKind >> default [

	^ nil
]

{ #category : 'converting' }
CELWrapperKind >> jsonFor: aValue in: aRun [

	^ scalar jsonFor: aValue in: aRun
]

{ #category : 'initialization' }
CELWrapperKind >> setScalar: aScalarKind type: aType [

	scalar := aScalarKind.
	type := aType
]

{ #category : 'converting' }
CELWrapperKind >> valueFromProgram: anObject named: aLabel in: aRun [

	^ scalar valueFromProgram: anObject named: aLabel in: aRun
]

{ #category : 'converting' }
CELWrapperKind >> valueFromRule: aValue named: aLabel in: aRun [

	^ aValue ifNil: [ self ] ifNotNil: [ scalar valueFromRule: aValue named: aLabel in: aRun ]
]
