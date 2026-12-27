"
I am a `google.protobuf.Value`, a `Struct` or a `ListValue`: a value of JSON. What a rule writes is converted, so each number becomes a `double`.
```smalltalk
environment := CELEnvironment new schema: CELProtobufSchema new.
kind := environment messageKindNamed: 'google.protobuf.Value'.
kind type. ""dyn""
kind valueFromRule: #( 1 true ) named: 'The field' in: (environment runWith: Dictionary new) ""#(1.0 true)""
```
Null is a value of a `Value`. It is no `Struct` and no `ListValue`.
"
Class {
	#name : 'CELJSONKind',
	#superclass : 'CELFieldKind',
	#instVars : [
		'default'
	],
	#category : 'CEL-Protobuf',
	#package : 'CEL',
	#tag : 'Protobuf'
}

{ #category : 'instance creation' }
CELJSONKind class >> type: aType default: aValue [

	^ self new setType: aType default: aValue
]

{ #category : 'estimating' }
CELJSONKind >> assignmentCostOf: aShape [
	"This costs less than to write the value as a text."

	^ CELRange from: 0 to: aShape textCost largest
]

{ #category : 'accessing' }
CELJSONKind >> default [

	^ default
]

{ #category : 'testing' }
CELJSONKind >> isDynamic [

	^ true
]

{ #category : 'converting' }
CELJSONKind >> jsonFor: aValue in: aRun [
	"It is JSON already."

	^ aValue
]

{ #category : 'testing' }
CELJSONKind >> retainsNull [
	"A Value can hold the null of JSON. A Struct and a ListValue cannot."

	^ type isDyn
]

{ #category : 'initialization' }
CELJSONKind >> setType: aType default: aValue [

	type := aType.
	default := aValue
]

{ #category : 'converting' }
CELJSONKind >> valueFromProgram: anObject named: aLabel in: aRun [

	| value |
	value := anObject asCELValueIn: aRun.
	^ value isCELValue
		  ifTrue: [ self valueFromRule: value named: aLabel in: aRun ]
		  ifFalse: [ value ]
]

{ #category : 'converting' }
CELJSONKind >> valueFromRule: aValue named: aLabel in: aRun [
	"All numbers become doubles, and all keys must be texts."

	^ (type isDyn or: [ type accepts: aValue celType ])
		  ifTrue: [ aValue celJSONIn: aRun ]
		  ifFalse: [ self mismatch: aValue named: aLabel ]
]
