"
I say what names an enumeration of Protobuf has, and which number each one stands for. In a rule the names are integers. The first one is the default.

```smalltalk
status := CELEnumDefinition named: 'shop.Status' values: { 'UNKNOWN' -> 0. 'OPEN' -> 1 }.
status nameOf: 1. ""'OPEN'""
status nameOf: 7. ""nil""
status default ""0""
```
"
Class {
	#name : 'CELEnumDefinition',
	#superclass : 'Object',
	#instVars : [
		'name',
		'names',
		'numbers'
	],
	#category : 'CEL-Protobuf',
	#package : 'CEL',
	#tag : 'Protobuf'
}

{ #category : 'instance creation' }
CELEnumDefinition class >> named: aString values: associations [
	"The associations go from a name to a number. Their order counts, because the first one is the default."

	^ self new setName: aString values: associations
]

{ #category : 'accessing' }
CELEnumDefinition >> default [

	^ numbers first
]

{ #category : 'accessing' }
CELEnumDefinition >> name [

	^ name
]

{ #category : 'accessing' }
CELEnumDefinition >> nameOf: anInteger [
	"Answer the name for the number, or nil: a message can hold a number that no name stands for. If two names have the same number, the first one counts."

	| index |
	index := numbers indexOf: anInteger.
	^ index = 0 ifFalse: [ names at: index ]
]

{ #category : 'enumerating' }
CELEnumDefinition >> namesAndNumbersDo: aBlock [

	names with: numbers do: aBlock
]

{ #category : 'printing' }
CELEnumDefinition >> printOn: aStream [

	super printOn: aStream.
	aStream << '(' << name << ')'
]

{ #category : 'initialization' }
CELEnumDefinition >> setName: aString values: associations [

	associations ifEmpty: [ CELSignatureError signal: ('The enumeration "{1}" has no values' format: { aString }) ].
	name := aString.
	names := associations collect: [ :each | each key asString ] as: Array.
	numbers := associations collect: [ :each | each value ] as: Array
]
