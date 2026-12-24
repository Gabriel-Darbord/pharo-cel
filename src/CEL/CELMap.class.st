"
I am a map of CEL. The numbers that are equal are the same key, so `{1: ""a""}[1.0]` is `""a""`.

```smalltalk
CEL evaluate: '{1: ""a""}[1.0]' ""'a'""
```
"
Class {
	#name : 'CELMap',
	#superclass : 'Object',
	#category : 'CEL-Values',
	#package : 'CEL',
	#tag : 'Values'
}

{ #category : 'values' }
CELMap >> asCELValueIn: aRun [

	^ self
]

{ #category : 'accessing' }
CELMap >> at: aKey in: aRun ifAbsent: aBlock [
	"The key is a value of CEL. A value that cannot be a key is not in me."

	| key |
	key := aKey celKey ifNil: [ ^ aBlock value ].
	aRun spend: aKey celReadingCost.
	^ self atKey: key in: aRun ifAbsent: aBlock
]

{ #category : 'accessing' }
CELMap >> atKey: aKey in: aRun ifAbsent: aBlock [
	"The key is a boolean, a string, or a number that is an integer when it can be one. See #celKey."

	^ self subclassResponsibility
]

{ #category : 'writing' }
CELMap >> celDescribeWith: aDescriber [

	aDescriber writeMap: self
]

{ #category : 'values' }
CELMap >> celEquals: aValue in: aRun [

	(aValue celType == self celType and: [ aValue size = self size ]) ifFalse: [ ^ false ].
	(self keysIn: aRun) do: [ :key |
			| other |
			aRun spend: 1.
			aRun require: key.
			other := aValue at: key in: aRun ifAbsent: [ ^ false ].
			((aRun require: (self at: key in: aRun ifAbsent: [ ^ false ])) celEquals: (aRun require: other) in: aRun) ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'values' }
CELMap >> celFieldAt: aName in: aRun [

	^ self atKey: aName in: aRun ifAbsent: [ CELFailure noSuchKey ]
]

{ #category : 'comprehensions' }
CELMap >> celFirstOf: elements at: anInteger in: aRun [

	^ elements celElementAt: anInteger in: aRun
]

{ #category : 'values' }
CELMap >> celHasFieldAt: aName in: aRun [

	self atKey: aName in: aRun ifAbsent: [ ^ false ].
	^ true
]

{ #category : 'values' }
CELMap >> celIsZero [

	^ self size = 0
]

{ #category : 'converting' }
CELMap >> celJSONIn: aRun [
	"In JSON only a text can be a key."

	| keys values |
	keys := self keysIn: aRun.
	keys detect: [ :key | key celType ~~ CELType string ] ifFound: [ :key |
			^ CELFailure kind: #typeMismatch message: ('A key of JSON is a string, and not "{1}"' format: { key celType runtimeName }) ].
	values := (keys collect: [ :key | self at: key in: aRun ifAbsent: [ nil ] ]) celJSONIn: aRun.
	^ values isCELValue
		  ifTrue: [ CELEntriesMap keys: keys values: values ifRepeated: [  ] ]
		  ifFalse: [ values ]
]

{ #category : 'values' }
CELMap >> celOptionalFieldAt: aName in: aRun [

	| value |
	value := self atKey: aName in: aRun ifAbsent: [ ^ CELOptional none ].
	^ value isCELValue
		  ifTrue: [ CELOptional with: value ]
		  ifFalse: [ value ]
]

{ #category : 'comprehensions' }
CELMap >> celRangeIn: aRun [

	^ self keysIn: aRun
]

{ #category : 'comprehensions' }
CELMap >> celSecondOf: elements at: anInteger in: aRun [

	| key |
	key := elements celElementAt: anInteger in: aRun.
	key isCELValue ifFalse: [ ^ key ].
	^ self at: key in: aRun ifAbsent: [ CELFailure noSuchKey ]
]

{ #category : 'values' }
CELMap >> celSize [

	^ self size
]

{ #category : 'values' }
CELMap >> celType [

	^ CELType map
]

{ #category : 'values' }
CELMap >> celWriteWith: aFormatter [

	aFormatter writeMap: self
]

{ #category : 'testing' }
CELMap >> includes: aKey in: aRun [

	self at: aKey in: aRun ifAbsent: [ ^ false ].
	^ true
]

{ #category : 'enumerating' }
CELMap >> keysIn: aRun [
	"Answer my keys as values of CEL."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
CELMap >> size [

	^ self subclassResponsibility
]
