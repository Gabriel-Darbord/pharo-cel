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
