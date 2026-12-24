"
I add functions of numbers, all in the namespace `math`: `greatest` and `least` with any number of arguments, rounding, tests such as `isNaN`, and operations on bits.

```smalltalk
CEL evaluate: 'math.greatest(1, 2.5, 2u)' ""2.5""
```
"
Class {
	#name : 'CELMathLibrary',
	#superclass : 'CELLibrary',
	#category : 'CEL-Library',
	#package : 'CEL',
	#tag : 'Library'
}

{ #category : 'testing' }
CELMathLibrary class >> isExtra [

	^ true
]

{ #category : 'functions' }
CELMathLibrary >> absoluteValueOf: aNumber [

	<cel: 'math.abs(double) -> double'>
	<cel: 'math.abs(uint) -> uint'>
	^ aNumber celType == CELType uint
		  ifTrue: [ aNumber ]
		  ifFalse: [ aNumber abs ]
]

{ #category : 'functions' }
CELMathLibrary >> absoluteValueOfInt: anInteger [

	<cel: 'math.abs(int) -> int'>
	^ anInteger abs checkedAsCELInt
]

{ #category : 'private' }
CELMathLibrary >> allBits [

	^ 16rFFFFFFFFFFFFFFFF
]

{ #category : 'functions - bits' }
CELMathLibrary >> bitNotOfInt: anInteger [

	<cel: 'math.bitNot(int) -> int'>
	^ anInteger bitInvert
]

{ #category : 'functions - bits' }
CELMathLibrary >> bitNotOfUint: anUnsigned [

	<cel: 'math.bitNot(uint) -> uint'>
	^ CELUnsigned value: self allBits - anUnsigned value
]

{ #category : 'functions' }
CELMathLibrary >> ceilingOf: aFloat [

	<cel: 'math.ceil(double) -> double'>
	^ self round: aFloat with: [ :number | number ceiling ]
]

{ #category : 'private' }
CELMathLibrary >> choose: aSelector from: aCollection in: aRun [

	| best |
	aCollection ifEmpty: [ ^ self invalid: 'A list without elements has no greatest and no least element' ].
	1 to: aCollection size do: [ :index |
			| element |
			element := self element: index of: aCollection in: aRun.
			element celNumber ifNil: [ ^ CELFailure noOverloadOf: 'math.greatest or math.least' for: { element celType } ].
			best := best ifNil: [ element ] ifNotNil: [ self perform: aSelector with: best with: element ].
			best isCELValue ifFalse: [ ^ best ] ].
	^ best
]

{ #category : 'functions' }
CELMathLibrary >> floorOf: aFloat [

	<cel: 'math.floor(double) -> double'>
	^ self round: aFloat with: [ :number | number floor ]
]

{ #category : 'functions' }
CELMathLibrary >> greatestIn: aCollection in: aRun [

	<cel: 'math.@max(list<double>) -> double' cost: #firstPlusOneCost:>
	<cel: 'math.@max(list<int>) -> int' cost: #firstPlusOneCost:>
	<cel: 'math.@max(list<uint>) -> uint' cost: #firstPlusOneCost:>
	^ self choose: #greatestOf:and: from: aCollection in: aRun
]

{ #category : 'functions' }
CELMathLibrary >> greatestOf: aNumber [

	<cel: 'math.@max(double) -> double'>
	<cel: 'math.@max(int) -> int'>
	<cel: 'math.@max(uint) -> uint'>
	<cel: 'math.@min(double) -> double'>
	<cel: 'math.@min(int) -> int'>
	<cel: 'math.@min(uint) -> uint'>
	^ aNumber
]

{ #category : 'functions' }
CELMathLibrary >> greatestOf: aNumber and: anotherNumber [

	<cel: 'math.@max(double, double) -> double'>
	<cel: 'math.@max(int, int) -> int'>
	<cel: 'math.@max(uint, uint) -> uint'>
	<cel: 'math.@max(int, uint) -> dyn'>
	<cel: 'math.@max(int, double) -> dyn'>
	<cel: 'math.@max(double, int) -> dyn'>
	<cel: 'math.@max(double, uint) -> dyn'>
	<cel: 'math.@max(uint, int) -> dyn'>
	<cel: 'math.@max(uint, double) -> dyn'>
	(aNumber celNumber isNaN or: [ anotherNumber celNumber isNaN ]) ifTrue: [ ^ self invalid: 'NaN has no order' ].
	^ (self is: aNumber below: anotherNumber)
		  ifTrue: [ anotherNumber ]
		  ifFalse: [ aNumber ]
]

{ #category : 'functions - bits' }
CELMathLibrary >> int: anInteger bitAnd: anotherInteger [

	<cel: 'math.bitAnd(int, int) -> int'>
	^ anInteger bitAnd: anotherInteger
]

{ #category : 'functions - bits' }
CELMathLibrary >> int: anInteger bitOr: anotherInteger [

	<cel: 'math.bitOr(int, int) -> int'>
	^ anInteger bitOr: anotherInteger
]

{ #category : 'functions - bits' }
CELMathLibrary >> int: anInteger bitXor: anotherInteger [

	<cel: 'math.bitXor(int, int) -> int'>
	^ anInteger bitXor: anotherInteger
]

{ #category : 'functions - bits' }
CELMathLibrary >> int: anInteger shiftLeft: aCount [

	<cel: 'math.bitShiftLeft(int, int) -> int'>
	^ self shift: anInteger by: aCount to: [ :bits | self signed: bits ]
]

{ #category : 'functions - bits' }
CELMathLibrary >> int: anInteger shiftRight: aCount [
	"The bits that come in on the left are zero, for a negative number too."

	<cel: 'math.bitShiftRight(int, int) -> int'>
	^ self shiftRight: anInteger by: aCount to: [ :bits | self signed: bits ]
]

{ #category : 'private' }
CELMathLibrary >> is: aNumber below: anotherNumber [
	"An integer is compared with a double as a double."

	| number other |
	number := aNumber celNumber.
	other := anotherNumber celNumber.
	^ number isFloat = other isFloat
		  ifTrue: [ number < other ]
		  ifFalse: [ number asFloat < other asFloat ]
]

{ #category : 'functions' }
CELMathLibrary >> isFinite: aFloat [

	<cel: 'math.isFinite(double) -> bool'>
	^ aFloat isFinite
]

{ #category : 'functions' }
CELMathLibrary >> isInfinite: aFloat [

	<cel: 'math.isInf(double) -> bool'>
	^ aFloat isInfinite
]

{ #category : 'functions' }
CELMathLibrary >> isNaN: aFloat [

	<cel: 'math.isNaN(double) -> bool'>
	^ aFloat isNaN
]

{ #category : 'functions' }
CELMathLibrary >> leastIn: aCollection in: aRun [

	<cel: 'math.@min(list<double>) -> double' cost: #firstPlusOneCost:>
	<cel: 'math.@min(list<int>) -> int' cost: #firstPlusOneCost:>
	<cel: 'math.@min(list<uint>) -> uint' cost: #firstPlusOneCost:>
	^ self choose: #leastOf:and: from: aCollection in: aRun
]

{ #category : 'functions' }
CELMathLibrary >> leastOf: aNumber and: anotherNumber [

	<cel: 'math.@min(double, double) -> double'>
	<cel: 'math.@min(int, int) -> int'>
	<cel: 'math.@min(uint, uint) -> uint'>
	<cel: 'math.@min(int, uint) -> dyn'>
	<cel: 'math.@min(int, double) -> dyn'>
	<cel: 'math.@min(double, int) -> dyn'>
	<cel: 'math.@min(double, uint) -> dyn'>
	<cel: 'math.@min(uint, int) -> dyn'>
	<cel: 'math.@min(uint, double) -> dyn'>
	(aNumber celNumber isNaN or: [ anotherNumber celNumber isNaN ]) ifTrue: [ ^ self invalid: 'NaN has no order' ].
	^ (self is: anotherNumber below: aNumber)
		  ifTrue: [ anotherNumber ]
		  ifFalse: [ aNumber ]
]

{ #category : 'macros' }
CELMathLibrary >> macro: aName function: aFunctionName [
	"One or two arguments are given to the function as they are, more of them as a list."

	^ CELMacro function: aName arguments: nil expansion: [ :call |
			  | arguments |
			  arguments := call arguments.
			  arguments ifEmpty: [ call signal: ('{1} needs at least one argument' format: { aName }) at: call node expected: 'a number' ].
			  (arguments size = 1 and: [ arguments first canBeNumbers ]) ifFalse: [
					  arguments do: [ :each |
						  each canBeNumber ifFalse: [ call signal: ('{1} takes numbers only' format: { aName }) at: each expected: 'a number' ] ] ].
			  arguments size > 2 ifTrue: [ arguments := { (call listOf: arguments) } ].
			  call expandedTo: (call call: aFunctionName on: nil with: arguments) ]
]

{ #category : 'accessing' }
CELMathLibrary >> macros [

	^ {
		  (self macro: 'math.greatest' function: 'math.@max').
		  (self macro: 'math.least' function: 'math.@min') }
]

{ #category : 'private' }
CELMathLibrary >> negativeShift [

	^ self invalid: 'Bits cannot be shifted by a negative number'
]

{ #category : 'private' }
CELMathLibrary >> round: aFloat with: aBlock [
	"A large double has no fraction, and infinity stays what it is. Zero keeps the sign of the number."

	| result |
	(aFloat isFinite and: [ aFloat abs < 4503599627370496.0 ]) ifFalse: [ ^ aFloat ].
	result := (aBlock value: aFloat) asFloat.
	^ (result = 0.0 and: [ aFloat signBit = 1 ])
		  ifTrue: [ Float negativeZero ]
		  ifFalse: [ result ]
]

{ #category : 'functions' }
CELMathLibrary >> roundingOf: aFloat [
	"A half is rounded away from zero."

	<cel: 'math.round(double) -> double'>
	^ self round: aFloat with: [ :number |
			  number fractionPart abs < 0.5
				  ifTrue: [ number truncated ]
				  ifFalse: [ number truncated + number sign ] ]
]

{ #category : 'private' }
CELMathLibrary >> shift: anInteger by: aCount to: aBlock [
	"The block gets the 64 bits that are left, as a positive number."

	aCount < 0 ifTrue: [ ^ self negativeShift ].
	^ aBlock value: (aCount > 63
			   ifTrue: [ 0 ]
			   ifFalse: [ (anInteger bitShift: aCount) bitAnd: self allBits ])
]

{ #category : 'private' }
CELMathLibrary >> shiftRight: anInteger by: aCount to: aBlock [

	aCount < 0 ifTrue: [ ^ self negativeShift ].
	^ aBlock value: ((anInteger bitAnd: self allBits) bitShift: (aCount min: 64) negated)
]

{ #category : 'functions' }
CELMathLibrary >> signOf: aNumber [
	"The sign of -0.0 is 0.0."

	<cel: 'math.sign(double) -> double'>
	<cel: 'math.sign(int) -> int'>
	<cel: 'math.sign(uint) -> uint'>
	aNumber celType == CELType int ifTrue: [ ^ aNumber sign ].
	aNumber celType == CELType uint ifTrue: [ ^ CELUnsigned value: aNumber value sign ].
	aNumber isNaN ifTrue: [ ^ aNumber ].
	^ aNumber = 0.0
		  ifTrue: [ 0.0 ]
		  ifFalse: [ aNumber sign asFloat ]
]

{ #category : 'private' }
CELMathLibrary >> signed: anInteger [

	^ anInteger > 16r7FFFFFFFFFFFFFFF
		  ifTrue: [ anInteger - 16r10000000000000000 ]
		  ifFalse: [ anInteger ]
]

{ #category : 'functions' }
CELMathLibrary >> squareRootOf: aNumber [
	"A negative number has none, so the result is not a number."

	<cel: 'math.sqrt(double) -> double'>
	<cel: 'math.sqrt(int) -> double'>
	<cel: 'math.sqrt(uint) -> double'>
	| float |
	float := aNumber celNumber asFloat.
	^ (float isNaN or: [ float < 0.0 ])
		  ifTrue: [ Float nan ]
		  ifFalse: [
				  float isInfinite
					  ifTrue: [ float ]
					  ifFalse: [ float sqrt ] ]
]

{ #category : 'functions' }
CELMathLibrary >> truncationOf: aFloat [

	<cel: 'math.trunc(double) -> double'>
	^ self round: aFloat with: [ :number | number truncated ]
]

{ #category : 'functions - bits' }
CELMathLibrary >> uint: anUnsigned bitAnd: anotherUnsigned [

	<cel: 'math.bitAnd(uint, uint) -> uint'>
	^ CELUnsigned value: (anUnsigned value bitAnd: anotherUnsigned value)
]

{ #category : 'functions - bits' }
CELMathLibrary >> uint: anUnsigned bitOr: anotherUnsigned [

	<cel: 'math.bitOr(uint, uint) -> uint'>
	^ CELUnsigned value: (anUnsigned value bitOr: anotherUnsigned value)
]

{ #category : 'functions - bits' }
CELMathLibrary >> uint: anUnsigned bitXor: anotherUnsigned [

	<cel: 'math.bitXor(uint, uint) -> uint'>
	^ CELUnsigned value: (anUnsigned value bitXor: anotherUnsigned value)
]

{ #category : 'functions - bits' }
CELMathLibrary >> uint: anUnsigned shiftLeft: aCount [

	<cel: 'math.bitShiftLeft(uint, int) -> uint'>
	^ self shift: anUnsigned value by: aCount to: [ :bits | CELUnsigned value: bits ]
]

{ #category : 'functions - bits' }
CELMathLibrary >> uint: anUnsigned shiftRight: aCount [

	<cel: 'math.bitShiftRight(uint, int) -> uint'>
	^ self shiftRight: anUnsigned value by: aCount to: [ :bits | CELUnsigned value: bits ]
]
