"
I have the operators of the specification, and the functions on texts, lists, maps and types that every implementation of CEL has.

```smalltalk
CEL evaluate: 'size([1, 2]) + ""abc"".size()' ""5""
```
"
Class {
	#name : 'CELStandardLibrary',
	#superclass : 'CELLibrary',
	#category : 'CEL-Library',
	#package : 'CEL',
	#tag : 'Library'
}

{ #category : 'comparing' }
CELStandardLibrary >> boolean: aBoolean isAfter: anotherBoolean [

	<cel: '_>_(bool, bool) -> bool'>
	^ aBoolean and: [ anotherBoolean not ]
]

{ #category : 'comparing' }
CELStandardLibrary >> boolean: aBoolean isBefore: anotherBoolean [
	"False is before true."

	<cel: '_<_(bool, bool) -> bool'>
	^ anotherBoolean and: [ aBoolean not ]
]

{ #category : 'comparing' }
CELStandardLibrary >> boolean: aBoolean isNotAfter: anotherBoolean [

	<cel: '_<=_(bool, bool) -> bool'>
	^ anotherBoolean or: [ aBoolean not ]
]

{ #category : 'comparing' }
CELStandardLibrary >> boolean: aBoolean isNotBefore: anotherBoolean [

	<cel: '_>=_(bool, bool) -> bool'>
	^ aBoolean or: [ anotherBoolean not ]
]

{ #category : 'comparing' }
CELStandardLibrary >> bytes: aByteArray areAfter: anotherByteArray [

	<cel: '_>_(bytes, bytes) -> bool' cost: #smallerTextCost:>
	^ (self compareBytes: aByteArray with: anotherByteArray) > 0
]

{ #category : 'comparing' }
CELStandardLibrary >> bytes: aByteArray areBefore: anotherByteArray [

	<cel: '_<_(bytes, bytes) -> bool' cost: #smallerTextCost:>
	^ (self compareBytes: aByteArray with: anotherByteArray) < 0
]

{ #category : 'comparing' }
CELStandardLibrary >> bytes: aByteArray areNotAfter: anotherByteArray [

	<cel: '_<=_(bytes, bytes) -> bool' cost: #smallerTextCost:>
	^ (self compareBytes: aByteArray with: anotherByteArray) <= 0
]

{ #category : 'comparing' }
CELStandardLibrary >> bytes: aByteArray areNotBefore: anotherByteArray [

	<cel: '_>=_(bytes, bytes) -> bool' cost: #smallerTextCost:>
	^ (self compareBytes: aByteArray with: anotherByteArray) >= 0
]

{ #category : 'private' }
CELStandardLibrary >> compareBytes: aByteArray with: anotherByteArray [

	1 to: (aByteArray size min: anotherByteArray size) do: [ :index |
			| difference |
			difference := (aByteArray at: index) - (anotherByteArray at: index).
			difference = 0 ifFalse: [ ^ difference ] ].
	^ aByteArray size - anotherByteArray size
]

{ #category : 'spending rules' }
CELStandardLibrary >> comparisonsCost: shapes [
	"The cost of comparing the first value with each element of the list."

	^ shapes second size * (shapes first equalityCost min: shapes second elements equalityCost)
]

{ #category : 'private' }
CELStandardLibrary >> divisionByZero [

	^ CELFailure kind: #divisionByZero message: 'Division by zero'
]

{ #category : 'arithmetic' }
CELStandardLibrary >> double: aFloat minus: anotherFloat [

	<cel: '_-_(double, double) -> double'>
	^ aFloat - anotherFloat
]

{ #category : 'arithmetic' }
CELStandardLibrary >> double: aFloat over: anotherFloat [
	"IEEE 754 gives an infinity for a division by zero, where Pharo signals an error."

	<cel: '_/_(double, double) -> double'>
	anotherFloat = 0.0 ifFalse: [ ^ aFloat / anotherFloat ].
	(aFloat isNaN or: [ aFloat = 0.0 ]) ifTrue: [ ^ Float nan ].
	^ aFloat signBit = anotherFloat signBit
		  ifTrue: [ Float infinity ]
		  ifFalse: [ Float negativeInfinity ]
]

{ #category : 'arithmetic' }
CELStandardLibrary >> double: aFloat plus: anotherFloat [

	<cel: '_+_(double, double) -> double'>
	^ aFloat + anotherFloat
]

{ #category : 'arithmetic' }
CELStandardLibrary >> double: aFloat times: anotherFloat [

	<cel: '_*_(double, double) -> double'>
	^ aFloat * anotherFloat
]

{ #category : 'costs' }
CELStandardLibrary >> firstKeyCost: shapes [

	^ self costOfKey: shapes first
]

{ #category : 'arithmetic' }
CELStandardLibrary >> int: anInteger minus: anotherInteger [

	<cel: '_-_(int, int) -> int'>
	^ (anInteger - anotherInteger) checkedAsCELInt
]

{ #category : 'arithmetic' }
CELStandardLibrary >> int: anInteger modulo: anotherInteger [
	"The smallest integer divided by -1 is an overflow. As in cel-go, its remainder is one too, although it is zero."

	<cel: '_%_(int, int) -> int'>
	| quotient |
	anotherInteger = 0 ifTrue: [ ^ self modulusByZero ].
	quotient := (anInteger quo: anotherInteger) checkedAsCELInt.
	^ quotient isCELValue
		  ifTrue: [ anInteger rem: anotherInteger ]
		  ifFalse: [ quotient ]
]

{ #category : 'arithmetic' }
CELStandardLibrary >> int: anInteger over: anotherInteger [

	<cel: '_/_(int, int) -> int'>
	anotherInteger = 0 ifTrue: [ ^ self divisionByZero ].
	^ (anInteger quo: anotherInteger) checkedAsCELInt
]

{ #category : 'arithmetic' }
CELStandardLibrary >> int: anInteger plus: anotherInteger [

	<cel: '_+_(int, int) -> int'>
	^ (anInteger + anotherInteger) checkedAsCELInt
]

{ #category : 'arithmetic' }
CELStandardLibrary >> int: anInteger times: anotherInteger [

	<cel: '_*_(int, int) -> int'>
	^ (anInteger * anotherInteger) checkedAsCELInt
]

{ #category : 'comparing' }
CELStandardLibrary >> is: aValue differentFrom: anotherValue in: aRun [

	<cel: '_!=_(~A, ~A) -> bool' cost: nil size: nil spends: #smallerEqualityCost:>
	^ (aValue celEquals: anotherValue in: aRun) not
]

{ #category : 'comparing' }
CELStandardLibrary >> is: aValue equalTo: anotherValue in: aRun [

	<cel: '_==_(~A, ~A) -> bool' cost: nil size: nil spends: #smallerEqualityCost:>
	^ aValue celEquals: anotherValue in: aRun
]

{ #category : 'lists' }
CELStandardLibrary >> is: aValue inList: aCollection in: aRun [

	<cel: '@in(~A, list<~A>) -> bool' cost: #secondSize: size: nil spends: #comparisonsCost:>
	^ self list: aCollection includes: aValue in: aRun
]

{ #category : 'maps' }
CELStandardLibrary >> is: aKey inMap: aMap in: aRun [

	<cel: '@in(~A, map<~A, ~B>) -> bool' cost: nil size: nil spends: #firstKeyCost:>
	^ aMap includes: aKey in: aRun
]

{ #category : 'reading' }
CELStandardLibrary >> list: aCollection at: anIndex in: aRun [
	"The first element has the index 0. A double or an unsigned number is an index if it is a whole number."

	<cel: '_[_](list<~A>, int) -> ~A'>
	<celRuntime: '_[_](list<~A>, uint) -> ~A'>
	<celRuntime: '_[_](list<~A>, double) -> ~A'>
	| index |
	index := anIndex celKey.
	index isInteger ifFalse: [ ^ CELFailure kind: #invalidArgument message: 'The index of a list must be a whole number' ].
	^ (index between: 0 and: aCollection size - 1)
		  ifTrue: [ aCollection celElementAt: index + 1 in: aRun ]
		  ifFalse: [
				  CELFailure kind: #indexOutOfBounds message: ('The index {1} is outside of a list of size {2}' format: {
							   index.
							   aCollection size }) ]
]

{ #category : 'joining' }
CELStandardLibrary >> list: aCollection followedBy: anotherCollection [

	<cel: '_+_(list<~A>, list<~A>) -> list<~A>' cost: #sumOfSizes: size: #sumOfBothSizes:>
	^ aCollection asArray , anotherCollection asArray
]

{ #category : 'reading' }
CELStandardLibrary >> map: aMap at: aKey in: aRun [

	<cel: '_[_](map<~A, ~B>, ~A) -> ~B' cost: nil size: nil spends: #secondKeyCost:>
	^ self map: aMap at: aKey in: aRun ifAbsent: [ CELFailure noSuchKey ]
]

{ #category : 'evaluating' }
CELStandardLibrary >> map: aMap at: aKey in: aRun ifAbsent: aBlock [

	aKey celKey ifNil: [
		^ CELFailure kind: #unsupportedKey message: ('A map has no keys of the type "{1}"' format: { aKey celType runtimeName }) ].
	^ aMap at: aKey in: aRun ifAbsent: aBlock
]

{ #category : 'private' }
CELStandardLibrary >> modulusByZero [

	^ CELFailure kind: #modulusByZero message: 'Modulus by zero'
]

{ #category : 'arithmetic' }
CELStandardLibrary >> negatedDouble: aFloat [

	<cel: '-_(double) -> double'>
	^ aFloat negated
]

{ #category : 'arithmetic' }
CELStandardLibrary >> negatedInt: anInteger [

	<cel: '-_(int) -> int'>
	^ anInteger negated checkedAsCELInt
]

{ #category : 'logic' }
CELStandardLibrary >> not: aBoolean [

	<cel: '!_(bool) -> bool'>
	^ aBoolean not
]

{ #category : 'comparing' }
CELStandardLibrary >> number: aNumber isAbove: anotherNumber [

	<cel: '_>_(int, int) -> bool'>
	<cel: '_>_(uint, uint) -> bool'>
	<cel: '_>_(double, double) -> bool'>
	<celRuntime: '_>_(int, uint) -> bool'>
	<celRuntime: '_>_(uint, int) -> bool'>
	^ aNumber celNumber > anotherNumber celNumber
]

{ #category : 'comparing' }
CELStandardLibrary >> number: aNumber isAboveDouble: anotherNumber [
	"An integer that is compared with a double becomes a double first, as the official suite wants it."

	<celRuntime: '_>_(int, double) -> bool'>
	<celRuntime: '_>_(uint, double) -> bool'>
	<celRuntime: '_>_(double, int) -> bool'>
	<celRuntime: '_>_(double, uint) -> bool'>
	^ aNumber celNumber asFloat > anotherNumber celNumber asFloat
]

{ #category : 'comparing' }
CELStandardLibrary >> number: aNumber isAtLeast: anotherNumber [

	<cel: '_>=_(int, int) -> bool'>
	<cel: '_>=_(uint, uint) -> bool'>
	<cel: '_>=_(double, double) -> bool'>
	<celRuntime: '_>=_(int, uint) -> bool'>
	<celRuntime: '_>=_(uint, int) -> bool'>
	^ aNumber celNumber >= anotherNumber celNumber
]

{ #category : 'comparing' }
CELStandardLibrary >> number: aNumber isAtLeastDouble: anotherNumber [

	<celRuntime: '_>=_(int, double) -> bool'>
	<celRuntime: '_>=_(uint, double) -> bool'>
	<celRuntime: '_>=_(double, int) -> bool'>
	<celRuntime: '_>=_(double, uint) -> bool'>
	^ aNumber celNumber asFloat >= anotherNumber celNumber asFloat
]

{ #category : 'comparing' }
CELStandardLibrary >> number: aNumber isAtMost: anotherNumber [

	<cel: '_<=_(int, int) -> bool'>
	<cel: '_<=_(uint, uint) -> bool'>
	<cel: '_<=_(double, double) -> bool'>
	<celRuntime: '_<=_(int, uint) -> bool'>
	<celRuntime: '_<=_(uint, int) -> bool'>
	^ aNumber celNumber <= anotherNumber celNumber
]

{ #category : 'comparing' }
CELStandardLibrary >> number: aNumber isAtMostDouble: anotherNumber [

	<celRuntime: '_<=_(int, double) -> bool'>
	<celRuntime: '_<=_(uint, double) -> bool'>
	<celRuntime: '_<=_(double, int) -> bool'>
	<celRuntime: '_<=_(double, uint) -> bool'>
	^ aNumber celNumber asFloat <= anotherNumber celNumber asFloat
]

{ #category : 'comparing' }
CELStandardLibrary >> number: aNumber isBelow: anotherNumber [

	<cel: '_<_(int, int) -> bool'>
	<cel: '_<_(uint, uint) -> bool'>
	<cel: '_<_(double, double) -> bool'>
	<celRuntime: '_<_(int, uint) -> bool'>
	<celRuntime: '_<_(uint, int) -> bool'>
	^ aNumber celNumber < anotherNumber celNumber
]

{ #category : 'comparing' }
CELStandardLibrary >> number: aNumber isBelowDouble: anotherNumber [

	<celRuntime: '_<_(int, double) -> bool'>
	<celRuntime: '_<_(uint, double) -> bool'>
	<celRuntime: '_<_(double, int) -> bool'>
	<celRuntime: '_<_(double, uint) -> bool'>
	^ aNumber celNumber asFloat < anotherNumber celNumber asFloat
]

{ #category : 'costs' }
CELStandardLibrary >> secondTextCost: sizes [

	^ sizes second * 0.1
]

{ #category : 'reading' }
CELStandardLibrary >> sizeOf: aValue [

	<cel: 'size(string) -> int'>
	<cel: 'size(bytes) -> int'>
	<cel: 'size(list<~A>) -> int'>
	<cel: 'size(map<~A, ~B>) -> int'>
	<cel: 'string.size() -> int'>
	<cel: 'bytes.size() -> int'>
	<cel: 'list<~A>.size() -> int'>
	<cel: 'map<~A, ~B>.size() -> int'>
	^ aValue celSize
]

{ #category : 'costs' }
CELStandardLibrary >> smallerTextCost: sizes [

	^ (sizes first min: sizes second) * 0.1
]

{ #category : 'texts' }
CELStandardLibrary >> text: aString beginsWith: anotherString [

	<cel: 'string.startsWith(string) -> bool' cost: #secondTextCost:>
	^ aString beginsWith: anotherString
]

{ #category : 'texts' }
CELStandardLibrary >> text: aString contains: anotherString [

	<cel: 'string.contains(string) -> bool' cost: #productOfTextsCost:>
	^ anotherString isEmpty or: [ aString includesSubstring: anotherString ]
]

{ #category : 'texts' }
CELStandardLibrary >> text: aString endsWith: anotherString [

	<cel: 'string.endsWith(string) -> bool' cost: #secondTextCost:>
	^ aString endsWith: anotherString
]

{ #category : 'joining' }
CELStandardLibrary >> text: aString followedBy: anotherString [

	<cel: '_+_(string, string) -> string' cost: #bothTextsCost: size: #sumOfBothSizes:>
	<cel: '_+_(bytes, bytes) -> bytes' cost: #bothTextsCost: size: #sumOfBothSizes:>
	^ aString , anotherString
]

{ #category : 'texts' }
CELStandardLibrary >> text: aString matches: aPattern in: aRun [
	"Whether the regular expression matches a part of the text."

	<cel: 'string.matches(string) -> bool' cost: #patternCost: size: nil spends: #patternGrowthCost:>
	<cel: 'matches(string, string) -> bool' cost: #patternCost: size: nil spends: #patternGrowthCost:>
	| regex |
	regex := self regexFor: aPattern readingTimes: aString size in: aRun.
	^ regex isCELValue
		  ifTrue: [ regex matches: aString ]
		  ifFalse: [ regex ]
]

{ #category : 'reading' }
CELStandardLibrary >> typeOf: aValue [

	<cel: 'type(~A) -> type<~A>'>
	^ aValue celType
]

{ #category : 'arithmetic' }
CELStandardLibrary >> uint: anUnsigned minus: anotherUnsigned [

	<cel: '_-_(uint, uint) -> uint'>
	^ (anUnsigned value - anotherUnsigned value) checkedAsCELUint
]

{ #category : 'arithmetic' }
CELStandardLibrary >> uint: anUnsigned modulo: anotherUnsigned [

	<cel: '_%_(uint, uint) -> uint'>
	anotherUnsigned value = 0 ifTrue: [ ^ self modulusByZero ].
	^ CELUnsigned value: anUnsigned value \\ anotherUnsigned value
]

{ #category : 'arithmetic' }
CELStandardLibrary >> uint: anUnsigned over: anotherUnsigned [

	<cel: '_/_(uint, uint) -> uint'>
	anotherUnsigned value = 0 ifTrue: [ ^ self divisionByZero ].
	^ CELUnsigned value: anUnsigned value // anotherUnsigned value
]

{ #category : 'arithmetic' }
CELStandardLibrary >> uint: anUnsigned plus: anotherUnsigned [

	<cel: '_+_(uint, uint) -> uint'>
	^ (anUnsigned value + anotherUnsigned value) checkedAsCELUint
]

{ #category : 'arithmetic' }
CELStandardLibrary >> uint: anUnsigned times: anotherUnsigned [

	<cel: '_*_(uint, uint) -> uint'>
	^ (anUnsigned value * anotherUnsigned value) checkedAsCELUint
]

{ #category : 'comparing' }
CELStandardLibrary >> value: aValue isAfter: anotherValue [

	<cel: '_>_(string, string) -> bool' cost: #smallerTextCost:>
	<cel: '_>_(timestamp, timestamp) -> bool'>
	<cel: '_>_(duration, duration) -> bool'>
	^ aValue > anotherValue
]

{ #category : 'comparing' }
CELStandardLibrary >> value: aValue isBefore: anotherValue [

	<cel: '_<_(string, string) -> bool' cost: #smallerTextCost:>
	<cel: '_<_(timestamp, timestamp) -> bool'>
	<cel: '_<_(duration, duration) -> bool'>
	^ aValue < anotherValue
]

{ #category : 'comparing' }
CELStandardLibrary >> value: aValue isNotAfter: anotherValue [

	<cel: '_<=_(string, string) -> bool' cost: #smallerTextCost:>
	<cel: '_<=_(timestamp, timestamp) -> bool'>
	<cel: '_<=_(duration, duration) -> bool'>
	^ aValue <= anotherValue
]

{ #category : 'comparing' }
CELStandardLibrary >> value: aValue isNotBefore: anotherValue [

	<cel: '_>=_(string, string) -> bool' cost: #smallerTextCost:>
	<cel: '_>=_(timestamp, timestamp) -> bool'>
	<cel: '_>=_(duration, duration) -> bool'>
	^ aValue >= anotherValue
]
