"
I am a `google.protobuf.Timestamp` or a `google.protobuf.Duration`. A rule sees a value of the type `timestamp` or `duration`. A field that is not set is the start of 1970, or no time at all.
```smalltalk
environment := CELEnvironment new schema: CELProtobufSchema new.
kind := environment messageKindNamed: 'google.protobuf.Duration'.
kind type. ""duration""
kind default ""0:00:00:00""
```
"
Class {
	#name : 'CELTimeKind',
	#superclass : 'CELFieldKind',
	#instVars : [
		'default'
	],
	#category : 'CEL-Protobuf',
	#package : 'CEL',
	#tag : 'Protobuf'
}

{ #category : 'instance creation' }
CELTimeKind class >> type: aType default: aValue [

	^ self new setType: aType default: aValue
]

{ #category : 'accessing' }
CELTimeKind >> default [

	^ default
]

{ #category : 'converting' }
CELTimeKind >> jsonFor: aValue in: aRun [

	^ CELTimestampFormat protobufTextOf: (aValue celJSONIn: aRun)
]

{ #category : 'initialization' }
CELTimeKind >> setType: aType default: aValue [

	type := aType.
	default := aValue
]

{ #category : 'converting' }
CELTimeKind >> valueFromProgram: anObject named: aLabel in: aRun [

	^ type valueOf: anObject named: aLabel in: aRun
]

{ #category : 'converting' }
CELTimeKind >> valueFromRule: aValue named: aLabel in: aRun [

	aValue ifNil: [ ^ self ].
	^ (type accepts: aValue celType)
		  ifTrue: [ aValue ]
		  ifFalse: [ self mismatch: aValue named: aLabel ]
]
