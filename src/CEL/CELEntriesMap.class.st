"
I am a map that a rule made. I keep the order of the entries.

I do not use a hash table, because a rule from a stranger could have thousands of keys with the same hash. My first keys are compared one by one. If I have more, I sort them, and look for a key with a binary search.

```smalltalk
(CELEntriesMap keys: #( 'a' 'b' ) values: #( 1 2 ) ifRepeated: [ nil ]) size ""2""
```
"
Class {
	#name : 'CELEntriesMap',
	#superclass : 'CELMap',
	#instVars : [
		'keys',
		'values',
		'order'
	],
	#category : 'CEL-Values',
	#package : 'CEL',
	#tag : 'Values'
}

{ #category : 'instance creation' }
CELEntriesMap class >> empty [

	^ self keys: #(  ) values: #(  ) ifRepeated: [  ]
]

{ #category : 'instance creation' }
CELEntriesMap class >> keys: keys values: values ifRepeated: aBlock [
	"The keys are values of CEL that can be keys. If two of them are the same key, answer the value of the block."

	| map |
	map := self basicNew setKeys: keys values: values.
	^ map hasRepeatedKeys
		  ifTrue: [ aBlock value ]
		  ifFalse: [ map ]
]

{ #category : 'accessing' }
CELEntriesMap class >> searchLimit [
	"The number of keys that are compared one by one."

	^ 8
]

{ #category : 'converting' }
CELEntriesMap >> asPharoValueIn: aRun [

	| dictionary |
	aRun spend: keys size.
	dictionary := Dictionary new: keys size.
	keys with: values do: [ :key :value | dictionary at: (key asPharoValueIn: aRun) put: (value asPharoValueIn: aRun) ].
	^ dictionary
]

{ #category : 'accessing' }
CELEntriesMap >> atKey: aKey in: aRun ifAbsent: aBlock [

	| index |
	index := self indexOfKey: aKey.
	^ index = 0
		  ifTrue: [ aBlock value ]
		  ifFalse: [ values at: index ]
]

{ #category : 'private' }
CELEntriesMap >> compare: aKey with: anotherKey [
	"Answer a number below, at or above zero. Booleans come before numbers, and numbers before strings."

	| rank |
	rank := (self rankOf: aKey) - (self rankOf: anotherKey).
	rank = 0 ifFalse: [ ^ rank ].
	aKey = anotherKey ifTrue: [ ^ 0 ].
	aKey == false ifTrue: [ ^ -1 ].
	aKey == true ifTrue: [ ^ 1 ].
	^ aKey < anotherKey
		  ifTrue: [ -1 ]
		  ifFalse: [ 1 ]
]

{ #category : 'testing' }
CELEntriesMap >> hasRepeatedKeys [

	order ifNotNil: [
			order overlappingPairsDo: [ :a :b | a key = b key ifTrue: [ ^ true ] ].
			^ false ].
	keys withIndexDo: [ :key :index | (self indexOfKey: key celKey) = index ifFalse: [ ^ true ] ].
	^ false
]

{ #category : 'private' }
CELEntriesMap >> indexOfKey: aKey [

	order ifNotNil: [ ^ self sortedIndexOfKey: aKey ].
	keys withIndexDo: [ :key :index | key celKey = aKey ifTrue: [ ^ index ] ].
	^ 0
]

{ #category : 'enumerating' }
CELEntriesMap >> keysIn: aRun [

	^ keys
]

{ #category : 'private' }
CELEntriesMap >> rankOf: aKey [

	aKey isNumber ifTrue: [ ^ 1 ].
	^ aKey isString
		  ifTrue: [ 2 ]
		  ifFalse: [ 0 ]
]

{ #category : 'initialization' }
CELEntriesMap >> setKeys: anArray values: anotherArray [

	keys := anArray.
	values := anotherArray.
	keys size > self class searchLimit ifTrue: [ self sortKeys ]
]

{ #category : 'accessing' }
CELEntriesMap >> size [

	^ keys size
]

{ #category : 'initialization' }
CELEntriesMap >> sortKeys [
	"Each element of the order is a key and its index."

	order := (keys withIndexCollect: [ :key :index | key celKey -> index ]) sort: [ :a :b | (self compare: a key with: b key) <= 0 ]
]

{ #category : 'private' }
CELEntriesMap >> sortedIndexOfKey: aKey [

	| low high |
	low := 1.
	high := order size.
	[ low <= high ] whileTrue: [
			| middle comparison |
			middle := low + high // 2.
			comparison := self compare: aKey with: (order at: middle) key.
			comparison = 0 ifTrue: [ ^ (order at: middle) value ].
			comparison < 0
				ifTrue: [ high := middle - 1 ]
				ifFalse: [ low := middle + 1 ] ].
	^ 0
]

{ #category : 'accessing' }
CELEntriesMap >> values [

	^ values
]
