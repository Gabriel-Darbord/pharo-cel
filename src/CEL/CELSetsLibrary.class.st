"
I add functions that take two lists as sets: `sets.contains`, `sets.equivalent` and `sets.intersects`. Two elements are the same if they are equal in CEL, so `1` and `1.0` are.

```smalltalk
CEL evaluate: 'sets.contains([1, 2, 3], [3, 1.0])' ""true""
```
"
Class {
	#name : 'CELSetsLibrary',
	#superclass : 'CELLibrary',
	#category : 'CEL-Library',
	#package : 'CEL',
	#tag : 'Library'
}

{ #category : 'testing' }
CELSetsLibrary class >> isExtra [

	^ true
]

{ #category : 'functions' }
CELSetsLibrary >> set: aCollection contains: anotherCollection in: aRun [

	<cel: 'sets.contains(list<~T>, list<~T>) -> bool' cost: #pairsCost: size: nil spends: #pairsOfElementsCost:>
	^ self list: aCollection includesAll: anotherCollection in: aRun
]

{ #category : 'functions' }
CELSetsLibrary >> set: aCollection intersects: anotherCollection in: aRun [

	<cel: 'sets.intersects(list<~T>, list<~T>) -> bool' cost: #pairsCost: size: nil spends: #pairsOfElementsCost:>
	^ self list: aCollection includesAny: anotherCollection in: aRun
]

{ #category : 'functions' }
CELSetsLibrary >> set: aCollection isEquivalentTo: anotherCollection in: aRun [

	<cel: 'sets.equivalent(list<~T>, list<~T>) -> bool' cost: #twicePairsCost: size: nil spends: #twicePairsOfElementsCost:>
	^ self list: aCollection hasSameElementsAs: anotherCollection in: aRun
]
