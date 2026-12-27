"
I am a `google.protobuf.Any`. A message keeps a CELAny, and a rule sees the message in it.
```smalltalk
environment := CELEnvironment new schema: CELProtobufSchema new.
run := environment runWith: Dictionary new.
kind := environment messageKindNamed: 'google.protobuf.Any'.
packed := kind valueFromRule: 7 named: 'The field' in: run.
packed typeName. ""'google.protobuf.Int64Value'""
kind read: packed in: run. ""7""
kind default kind ""#noSuchField""
```
"
Class {
	#name : 'CELAnyKind',
	#superclass : 'CELFieldKind',
	#category : 'CEL-Protobuf',
	#package : 'CEL',
	#tag : 'Protobuf'
}

{ #category : 'estimating' }
CELAnyKind >> assignmentCostOf: aShape [

	^ aShape packingCost
]

{ #category : 'accessing' }
CELAnyKind >> default [
	"There is no message in it, and no type to make an empty one."

	^ CELFailure kind: #noSuchField message: 'The field of the type "google.protobuf.Any" is not set, so there is no message in it'
]

{ #category : 'converting' }
CELAnyKind >> describe: aValue with: aDescriber [

	aDescriber writeAny: aValue
]

{ #category : 'comparing' }
CELAnyKind >> is: aValue sameAs: anotherValue in: aRun [

	^ aValue is: anotherValue in: aRun
]

{ #category : 'testing' }
CELAnyKind >> isDynamic [

	^ true
]

{ #category : 'reading' }
CELAnyKind >> read: aValue in: aRun [

	^ aValue unpackedIn: aRun
]

{ #category : 'testing' }
CELAnyKind >> retainsNull [
	"Null is a value of JSON, so it can be in me."

	^ true
]

{ #category : 'converting' }
CELAnyKind >> valueFromProgram: anObject named: aLabel in: aRun [
	"The bytes are read only if a rule needs the message."

	^ anObject asCELAnyIn: aRun
]

{ #category : 'converting' }
CELAnyKind >> valueFromRule: aValue named: aLabel in: aRun [

	^ aValue celPackedIn: aRun
]
