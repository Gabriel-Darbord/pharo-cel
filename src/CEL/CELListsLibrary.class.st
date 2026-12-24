"
I add functions of lists: `slice`, `flatten`, `sort`, `sortBy`, `distinct`, `reverse`, `lists.range`, and `hasAll`, `hasAny`, `hasOnly` and `hasExactly`, which take the lists as sets.

```smalltalk
CEL evaluate: '[""ab"", ""c""].sortBy(s, size(s))' ""#('c' 'ab')""
```
"
Class {
	#name : 'CELListsLibrary',
	#superclass : 'CELLibrary',
	#category : 'CEL-Library',
	#package : 'CEL',
	#tag : 'Library'
}

{ #category : 'testing' }
CELListsLibrary class >> isExtra [

	^ true
]

{ #category : 'accessing' }
CELListsLibrary class >> maximumRange [
	"The longest list that `lists.range` makes, as in cel-go."

	^ 1000000
]

{ #category : 'private' }
CELListsLibrary >> add: aCollection depth: anInteger to: aStream in: aRun [

	aRun spend: aCollection size.
	1 to: aCollection size do: [ :index |
			| element |
			element := self element: index of: aCollection in: aRun.
			(anInteger > 0 and: [ element celType == CELType list ])
				ifTrue: [
						self
							add: element
							depth: anInteger - 1
							to: aStream
							in: aRun ]
				ifFalse: [ aStream nextPut: element ] ]
]

{ #category : 'private' }
CELListsLibrary >> comparisonCostOf: pairs type: aType [
	"Only texts and bytes take longer to compare when they are longer."

	| largest |
	(aType == CELType string or: [ aType == CELType bytes ]) ifFalse: [ ^ 0 ].
	largest := (pairs detectMax: [ :pair | pair key size ]) key size.
	^ (self sortCost: { pairs size }) * (largest // 10)
]

{ #category : 'spending rules' }
CELListsLibrary >> deepFlatteningCost: shapes [

	^ shapes first weight
]

{ #category : 'functions' }
CELListsLibrary >> distinct: aCollection in: aRun [

	<cel: 'list<~T>.distinct() -> list<~T>' cost: #firstPlusOneCost: size: #firstSizeOrLess: spends: #distinctionCost:>
	| distinct |
	distinct := OrderedCollection new.
	1 to: aCollection size do: [ :index |
			| element |
			element := self element: index of: aCollection in: aRun.
			aRun spend: distinct size.
			(self list: distinct includes: element in: aRun) ifFalse: [ distinct add: element ] ].
	^ distinct asArray
]

{ #category : 'spending rules' }
CELListsLibrary >> distinctionCost: shapes [

	| size |
	size := shapes first size.
	^ size * size * (shapes first elements equalityCost + 1)
]

{ #category : 'functions' }
CELListsLibrary >> flatten: aCollection depth: anInteger in: aRun [

	<cel: 'list<dyn>.flatten(int) -> list<dyn>' cost: nil size: nil spends: #deepFlatteningCost:>
	anInteger < 0 ifTrue: [ ^ self invalid: 'A list cannot be flattened to a negative depth' ].
	^ Array streamContents: [ :stream |
			  self
				  add: aCollection
				  depth: anInteger
				  to: stream
				  in: aRun ]
]

{ #category : 'functions' }
CELListsLibrary >> flatten: aCollection in: aRun [

	<cel: 'list<list<~T>>.flatten() -> list<~T>' cost: nil size: #flattenedSize: spends: #flatteningCost:>
	^ self flatten: aCollection depth: 1 in: aRun
]

{ #category : 'size rules' }
CELListsLibrary >> flattenedSize: shapes [

	^ CELRange from: 0 to: (shapes first size * (shapes first elements size max: 1)) largest
]

{ #category : 'spending rules' }
CELListsLibrary >> flatteningCost: shapes [

	^ shapes first size * (shapes first elements size + 1)
]

{ #category : 'spending rules' }
CELListsLibrary >> keysComparisonCost: shapes [
	"Only texts and bytes take longer to compare when they are longer."

	^ (self sortCost: { shapes last size }) * shapes last elements equalityCost
]

{ #category : 'functions' }
CELListsLibrary >> list: aCollection from: start to: end [

	<cel: 'list<~T>.slice(int, int) -> list<~T>' cost: #firstPlusOneCost: size: #firstSizeOrLess:>
	(start < 0 or: [ end > aCollection size or: [ start > end ] ]) ifTrue: [
			^ self invalid: ('A list of size {1} has no slice from {2} to {3}' format: {
						   aCollection size.
						   start.
						   end }) ].
	^ (aCollection copyFrom: start + 1 to: end) asArray
]

{ #category : 'functions' }
CELListsLibrary >> list: aCollection hasAll: anotherCollection in: aRun [

	<cel: 'list<~T>.hasAll(list<~T>) -> bool' cost: #pairsCost: size: nil spends: #pairsOfElementsCost:>
	^ self list: aCollection includesAll: anotherCollection in: aRun
]

{ #category : 'functions' }
CELListsLibrary >> list: aCollection hasAny: anotherCollection in: aRun [

	<cel: 'list<~T>.hasAny(list<~T>) -> bool' cost: #pairsCost: size: nil spends: #pairsOfElementsCost:>
	^ self list: aCollection includesAny: anotherCollection in: aRun
]

{ #category : 'functions' }
CELListsLibrary >> list: aCollection hasExactly: anotherCollection in: aRun [

	<cel: 'list<~T>.hasExactly(list<~T>) -> bool' cost: #twicePairsCost: size: nil spends: #twicePairsOfElementsCost:>
	^ self list: aCollection hasSameElementsAs: anotherCollection in: aRun
]

{ #category : 'functions' }
CELListsLibrary >> list: aCollection hasOnly: anotherCollection in: aRun [

	<cel: 'list<~T>.hasOnly(list<~T>) -> bool' cost: #pairsCost: size: nil spends: #pairsOfElementsCost:>
	^ self list: anotherCollection includesAll: aCollection in: aRun
]

{ #category : 'accessing' }
CELListsLibrary >> macros [

	^ { (CELMacro member: 'sortBy' arguments: 2 expansion: [ :call |
			   | keys |
			   keys := (call comprehension: CELCollectNode variables: 1) transform: (call argument: 2).
			   call expandedTo: (call bind: '@values' to: call target in: [ :values |
						    keys range: values.
						    call call: '@sortByAssociatedKeys' on: values with: { keys } ]) ]) }
]

{ #category : 'private' }
CELListsLibrary >> orderOf: aType [
	"Answer a block that tells whether one value of the type comes before another one, or nil."

	aType == CELType bool ifTrue: [ ^ [ :value :other | value not and: [ other ] ] ].
	aType == CELType bytes ifTrue: [ ^ [ :value :other | (CELStandardLibrary default compareBytes: value with: other) < 0 ] ].
	aType == CELType uint ifTrue: [ ^ [ :value :other | value value < other value ] ].
	^ ({
		   CELType int.
		   CELType double.
		   CELType string.
		   CELType timestamp.
		   CELType duration } includes: aType) ifTrue: [ [ :value :other | value < other ] ]
]

{ #category : 'spending rules' }
CELListsLibrary >> rangeCost: shapes [
	"The value counts, and not the size, which is that of a number."

	| maximum |
	maximum := self class maximumRange.
	^ (shapes first constantOf: CELType int)
		  ifNil: [ CELRange from: 0 to: maximum ]
		  ifNotNil: [ :number | CELRange exactly: ((number max: 0) min: maximum) ]
]

{ #category : 'size rules' }
CELListsLibrary >> rangeSize: shapes [

	^ self rangeCost: shapes
]

{ #category : 'functions' }
CELListsLibrary >> rangeTo: anInteger in: aRun [

	<cel: 'lists.range(int) -> list<int>' cost: nil size: #rangeSize: spends: #rangeCost:>
	(anInteger between: 0 and: self class maximumRange) ifFalse: [
		^ self invalid: ('The size of a range must be from 0 to {1}' format: { self class maximumRange }) ].
	aRun spend: anInteger.
	^ (0 to: anInteger - 1) asArray
]

{ #category : 'functions' }
CELListsLibrary >> reverseList: aCollection [

	<cel: 'list<~T>.reverse() -> list<~T>' cost: #firstPlusOneCost: size: #firstSize:>
	^ aCollection asArray reversed
]

{ #category : 'functions' }
CELListsLibrary >> sort: aCollection by: keys in: aRun [
	"The macro `sortBy` calls me with the keys of the elements."

	<cel: 'list<~T>.@sortByAssociatedKeys(list<int>) -> list<~T>' cost: #sortCost: size: #firstSize: spends: #keysComparisonCost:>
	<cel: 'list<~T>.@sortByAssociatedKeys(list<uint>) -> list<~T>' cost: #sortCost: size: #firstSize: spends: #keysComparisonCost:>
	<cel: 'list<~T>.@sortByAssociatedKeys(list<double>) -> list<~T>' cost: #sortCost: size: #firstSize: spends: #keysComparisonCost:>
	<cel: 'list<~T>.@sortByAssociatedKeys(list<bool>) -> list<~T>' cost: #sortCost: size: #firstSize: spends: #keysComparisonCost:>
	<cel: 'list<~T>.@sortByAssociatedKeys(list<duration>) -> list<~T>' cost: #sortCost: size: #firstSize: spends: #keysComparisonCost:>
	<cel: 'list<~T>.@sortByAssociatedKeys(list<timestamp>) -> list<~T>' cost: #sortCost: size: #firstSize: spends: #keysComparisonCost:>
	<cel: 'list<~T>.@sortByAssociatedKeys(list<string>) -> list<~T>' cost: #sortCost: size: #firstSize: spends: #keysComparisonCost:>
	<cel: 'list<~T>.@sortByAssociatedKeys(list<bytes>) -> list<~T>' cost: #sortCost: size: #firstSize: spends: #keysComparisonCost:>
	| pairs type isSmaller |
	aCollection size = keys size ifFalse: [ ^ self invalid: 'A list needs as many keys as elements to be sorted' ].
	keys ifEmpty: [ ^ #(  ) ].
	pairs := (1 to: keys size) collect: [ :index |
		         (self element: index of: keys in: aRun) -> (self element: index of: aCollection in: aRun) ].
	type := pairs first key celType.
	isSmaller := self orderOf: type.
	(isSmaller isNil or: [ pairs anySatisfy: [ :pair | pair key celType ~~ type ] ]) ifTrue: [
		^ self invalid: 'A list can only be sorted if its values have an order and one type' ].
	aRun spend: (self comparisonCostOf: pairs type: type).
	^ (pairs sorted: [ :pair :other | (isSmaller value: other key value: pair key) not ]) collect: [ :pair | pair value ]
]

{ #category : 'functions' }
CELListsLibrary >> sort: aCollection in: aRun [

	<cel: 'list<int>.sort() -> list<int>' cost: #sortCost: size: #firstSize: spends: #keysComparisonCost:>
	<cel: 'list<uint>.sort() -> list<uint>' cost: #sortCost: size: #firstSize: spends: #keysComparisonCost:>
	<cel: 'list<double>.sort() -> list<double>' cost: #sortCost: size: #firstSize: spends: #keysComparisonCost:>
	<cel: 'list<bool>.sort() -> list<bool>' cost: #sortCost: size: #firstSize: spends: #keysComparisonCost:>
	<cel: 'list<duration>.sort() -> list<duration>' cost: #sortCost: size: #firstSize: spends: #keysComparisonCost:>
	<cel: 'list<timestamp>.sort() -> list<timestamp>' cost: #sortCost: size: #firstSize: spends: #keysComparisonCost:>
	<cel: 'list<string>.sort() -> list<string>' cost: #sortCost: size: #firstSize: spends: #keysComparisonCost:>
	<cel: 'list<bytes>.sort() -> list<bytes>' cost: #sortCost: size: #firstSize: spends: #keysComparisonCost:>
	^ self sort: aCollection by: aCollection in: aRun
]

{ #category : 'costs' }
CELListsLibrary >> sortCost: sizes [

	^ sizes first * sizes first highBit + 1
]
