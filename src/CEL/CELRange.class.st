"
I am a size or a cost that is not known exactly before a rule runs: only that it is between my smallest and my largest number. The largest number is `Float infinity` when nothing limits it.

```smalltalk
(CELRange from: 1 to: 10) + (CELRange from: 0 to: 5) * 2 ""2 to 30""
```
"
Class {
	#name : 'CELRange',
	#superclass : 'Object',
	#instVars : [
		'smallest',
		'largest'
	],
	#category : 'CEL-Limits',
	#package : 'CEL',
	#tag : 'Limits'
}

{ #category : 'instance creation' }
CELRange class >> any [
	"Nothing is known, only that a size cannot be negative."

	^ self from: 0 to: Float infinity
]

{ #category : 'instance creation' }
CELRange class >> exactly: aNumber [

	^ self from: aNumber to: aNumber
]

{ #category : 'instance creation' }
CELRange class >> from: aNumber to: anotherNumber [

	^ self basicNew setSmallest: aNumber largest: anotherNumber
]

{ #category : 'accessing' }
CELRange class >> maximum [
	"Above this number I say that there is no limit, so that a rule cannot make the estimate itself expensive with ever larger numbers."

	^ 1 << 60
]

{ #category : 'arithmetic' }
CELRange >> * aRangeOrNumber [

	| other |
	other := aRangeOrNumber asCELRange.
	^ self class from: smallest * other smallest to: (self product: largest with: other largest)
]

{ #category : 'arithmetic' }
CELRange >> + aRangeOrNumber [

	| other |
	other := aRangeOrNumber asCELRange.
	^ self class from: smallest + other smallest to: largest + other largest
]

{ #category : 'comparing' }
CELRange >> = anObject [

	^ self class = anObject class and: [ smallest = anObject smallest and: [ largest = anObject largest ] ]
]

{ #category : 'converting' }
CELRange >> asCELRange [

	^ self
]

{ #category : 'arithmetic' }
CELRange >> ceiling [
	"Answer the range of whole numbers around me."

	^ self class from: smallest ceiling to: (self isLimited
			   ifTrue: [ largest ceiling ]
			   ifFalse: [ largest ])
]

{ #category : 'comparing' }
CELRange >> hash [

	^ smallest hash bitXor: largest hash
]

{ #category : 'arithmetic' }
CELRange >> highBit [
	"Whole numbers understand this too: it is how often one can halve them."

	^ self class from: smallest ceiling highBit to: (self isLimited
			   ifTrue: [ largest ceiling highBit ]
			   ifFalse: [ largest ])
]

{ #category : 'testing' }
CELRange >> isLimited [

	^ largest ~= Float infinity
]

{ #category : 'accessing' }
CELRange >> largest [

	^ largest
]

{ #category : 'arithmetic' }
CELRange >> max: aRangeOrNumber [

	| other |
	other := aRangeOrNumber asCELRange.
	^ self class from: (smallest max: other smallest) to: (largest max: other largest)
]

{ #category : 'arithmetic' }
CELRange >> min: aRangeOrNumber [

	| other |
	other := aRangeOrNumber asCELRange.
	^ self class from: (smallest min: other smallest) to: (largest min: other largest)
]

{ #category : 'arithmetic' }
CELRange >> or: aRange [
	"Answer the range of what is in me or in the other."

	^ self class from: (smallest min: aRange smallest) to: (largest max: aRange largest)
]

{ #category : 'arithmetic' }
CELRange >> orNothing [
	"Answer the range from zero to my largest number."

	^ self class from: 0 to: largest
]

{ #category : 'printing' }
CELRange >> printOn: aStream [

	aStream print: smallest.
	aStream << (self isLimited
		 ifTrue: [ ' to ' , largest printString ]
		 ifFalse: [ ' or more' ])
]

{ #category : 'private' }
CELRange >> product: aNumber with: anotherNumber [
	"Nothing done any number of times is nothing, but in floating point zero times infinity is no number."

	^ (aNumber = 0 or: [ anotherNumber = 0 ])
		  ifTrue: [ 0 ]
		  ifFalse: [ aNumber * anotherNumber ]
]

{ #category : 'initialization' }
CELRange >> setSmallest: aNumber largest: anotherNumber [

	smallest := aNumber min: self class maximum.
	largest := anotherNumber > self class maximum
		           ifTrue: [ Float infinity ]
		           ifFalse: [ anotherNumber ]
]

{ #category : 'accessing' }
CELRange >> smallest [

	^ smallest
]
