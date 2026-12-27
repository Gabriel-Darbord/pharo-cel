"
I am a map of Protobuf. One kind is that of the keys, another one is that of the values. A map without entries is the same as nothing.
```smalltalk
schema := CELProtobufSchema new.
schema message: 'shop.Order' do: [ :order | order map: 'labels' from: 'string' to: 'int32' ].
environment := CELEnvironment new schema: schema.
((environment messageNamed: 'shop.Order') fieldNamed: 'labels') type ""map<string,int>""
```
"
Class {
	#name : 'CELMapKind',
	#superclass : 'CELFieldKind',
	#instVars : [
		'key',
		'element'
	],
	#category : 'CEL-Protobuf',
	#package : 'CEL',
	#tag : 'Protobuf'
}

{ #category : 'instance creation' }
CELMapKind class >> from: aKeyKind to: aKind [

	^ self new setKey: aKeyKind element: aKind
]

{ #category : 'estimating' }
CELMapKind >> assignmentCostOf: aShape [

	^ CELRange
		  from: 0
		  to: ((element assignmentCostOf: aShape elements) + aShape keys equalityCost + 1 * aShape size + aShape keysCost) largest
]

{ #category : 'accessing' }
CELMapKind >> default [

	^ CELEntriesMap empty
]

{ #category : 'converting' }
CELMapKind >> describe: aValue with: aDescriber [

	aDescriber writeMap: aValue of: element
]

{ #category : 'testing' }
CELMapKind >> hasPresence [

	^ false
]

{ #category : 'comparing' }
CELMapKind >> is: aValue sameAs: anotherValue in: aRun [

	aValue size = anotherValue size ifFalse: [ ^ false ].
	aRun spend: aValue size.
	(aValue keysIn: aRun) with: aValue values do: [ :each :value |
			| other |
			other := anotherValue at: each in: aRun ifAbsent: [ ^ false ].
			(element is: value sameAs: other in: aRun) ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'testing' }
CELMapKind >> isDefault: aValue [

	^ aValue size = 0
]

{ #category : 'testing' }
CELMapKind >> isDynamic [

	^ element isDynamic
]

{ #category : 'testing' }
CELMapKind >> isSetInProgram: anObject named: aLabel in: aRun [
	"The entries are not looked at."

	^ anObject isDictionary
		  ifTrue: [ anObject isNotEmpty ]
		  ifFalse: [ self mismatch: (aRun require: (anObject asCELValueIn: aRun)) named: aLabel ]
]

{ #category : 'converting' }
CELMapKind >> jsonFor: aValue in: aRun [
	"In JSON each key is a text."

	aRun spend: aValue size.
	^ self
		  mapWith: ((aValue keysIn: aRun) collect: [ :each |
					   each celType == CELType string
						   ifTrue: [ each ]
						   ifFalse: [ (each asPharoValueIn: aRun) printString ] ])
		  and: (aValue values collect: [ :each | aRun require: (element jsonFor: each in: aRun) ])
]

{ #category : 'private' }
CELMapKind >> mapWith: keys and: values [

	^ CELEntriesMap keys: keys values: values ifRepeated: [ CELFailure kind: #repeatedKey message: 'A key is in the map twice' ]
]

{ #category : 'accessing' }
CELMapKind >> messageTypes [

	^ element messageTypes
]

{ #category : 'comparing' }
CELMapKind >> partsOf: anObject [

	^ anObject isCollection
		  ifTrue: [ anObject size ]
		  ifFalse: [ anObject celSize ]
]

{ #category : 'converting' }
CELMapKind >> pharoValueFor: aValue in: aRun [
	"The map of the kept values knows how to become a dictionary without too many collisions."

	^ (self mapWith: (aValue keysIn: aRun) and: (aValue values collect: [ :each | element pharoValueFor: each in: aRun ]))
		  asPharoValueIn: aRun
]

{ #category : 'reading' }
CELMapKind >> read: aValue in: aRun [

	| values |
	element isDynamic ifFalse: [ ^ aValue ].
	values := element readAll: aValue values in: aRun.
	^ values isCELValue
		  ifTrue: [ self mapWith: (aValue keysIn: aRun) and: values ]
		  ifFalse: [ values ]
]

{ #category : 'converting' }
CELMapKind >> requireComplete: aValue in: aRun [

	aRun spend: aValue size.
	aValue values do: [ :each | element requireComplete: each in: aRun ]
]

{ #category : 'estimating' }
CELMapKind >> rereadingCostOf: aShape [

	^ element isDynamic
		  ifTrue: [ aShape size orNothing ]
		  ifFalse: [ CELRange exactly: 0 ]
]

{ #category : 'initialization' }
CELMapKind >> setKey: aKeyKind element: aKind [

	key := aKeyKind.
	element := aKind.
	type := CELType mapFrom: aKeyKind type to: aKind type
]

{ #category : 'converting' }
CELMapKind >> valueFromProgram: anObject named: aLabel in: aRun [

	| keys values |
	anObject isDictionary ifFalse: [ ^ self mismatch: (aRun require: (anObject asCELValueIn: aRun)) named: aLabel ].
	aRun spend: anObject size.
	keys := OrderedCollection new: anObject size.
	values := OrderedCollection new: anObject size.
	anObject keysAndValuesDo: [ :rawKey :rawValue |
			| newKey value |
			(rawValue isNil and: [ element retainsNull not ]) ifTrue: [ ^ element mismatch: nil named: aLabel ].
			newKey := key valueFromProgram: rawKey named: aLabel in: aRun.
			newKey isCELValue ifFalse: [ ^ newKey ].
			value := element valueFromProgram: rawValue named: aLabel in: aRun.
			value isCELValue ifFalse: [ ^ value ].
			keys add: newKey.
			values add: value ].
	^ self mapWith: keys asArray and: values asArray
]

{ #category : 'converting' }
CELMapKind >> valueFromRule: aValue named: aLabel in: aRun [
	"An entry whose value null leaves out is not in the map."

	| keys values |
	(type accepts: aValue celType) ifFalse: [ ^ self mismatch: aValue named: aLabel ].
	aRun spend: aValue size.
	keys := OrderedCollection new: aValue size.
	values := OrderedCollection new: aValue size.
	(aValue keysIn: aRun) do: [ :each |
			| newKey value |
			newKey := aRun require: (key valueFromRule: (aRun require: each) named: aLabel in: aRun).
			value := aRun require: (aValue at: each in: aRun ifAbsent: [ CELFailure noSuchKey ]).
			value := aRun require: (element valueFromRule: value named: aLabel in: aRun).
			value == element ifFalse: [
					keys add: newKey.
					values add: value ] ].
	^ self mapWith: keys asArray and: values asArray
]
