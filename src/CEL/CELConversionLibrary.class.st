"
I have the functions that turn a value into one of another type. A text or a number that does not fit is an error, never another value.

```smalltalk
CEL evaluate: 'int(""42"") + int(3.9)' ""45""
```
"
Class {
	#name : 'CELConversionLibrary',
	#superclass : 'CELLibrary',
	#category : 'CEL-Library',
	#package : 'CEL',
	#tag : 'Library'
}

{ #category : 'private' }
CELConversionLibrary >> areDigits: aString [

	^ aString isNotEmpty and: [ aString allSatisfy: [ :each | each between: $0 and: $9 ] ]
]

{ #category : 'booleans' }
CELConversionLibrary >> boolFromString: aString [

	<cel: 'bool(string) -> bool'>
	(#( '1' 't' 'T' 'TRUE' 'true' 'True' ) includes: aString) ifTrue: [ ^ true ].
	(#( '0' 'f' 'F' 'FALSE' 'false' 'False' ) includes: aString) ifTrue: [ ^ false ].
	^ self cannotConvert: aString to: CELType bool
]

{ #category : 'bytes' }
CELConversionLibrary >> bytesFromString: aString [

	<cel: 'bytes(string) -> bytes' cost: #textCost: size: #encodedSize:>
	^ aString utf8Encoded
]

{ #category : 'private' }
CELConversionLibrary >> cannotConvert: aString to: aType [

	^ CELFailure kind: #invalidArgument message: ('"{1}" cannot be converted to "{2}"' format: {
				   (aString contractTo: 50).
				   aType runtimeName })
]

{ #category : 'costs' }
CELConversionLibrary >> decodedSize: shapes [
	"One to four bytes become one character."

	| size |
	size := shapes first size.
	^ CELRange from: (size smallest / 4) ceiling to: size largest
]

{ #category : 'numbers' }
CELConversionLibrary >> doubleFromNumber: aNumber [

	<cel: 'double(int) -> double'>
	<cel: 'double(uint) -> double'>
	^ aNumber celNumber asFloat
]

{ #category : 'numbers' }
CELConversionLibrary >> doubleFromString: aString [

	<cel: 'double(string) -> double' cost: #conversionCost:>
	| double |
	double := (CELDoubleFormat read: aString) ifNil: [ ^ self cannotConvert: aString to: CELType double ].
	^ (double isInfinite and: [ aString anySatisfy: [ :character | character isDigit ] ])
		  ifTrue: [ CELFailure overflow: CELType double ]
		  ifFalse: [ double ]
]

{ #category : 'time' }
CELConversionLibrary >> durationFromString: aString [

	<cel: 'duration(string) -> duration' cost: #conversionCost:>
	^ (CELDurationFormat read: aString) ifNil: [ self cannotConvert: aString to: CELType duration ]
]

{ #category : 'size rules' }
CELConversionLibrary >> encodedSize: shapes [
	"One character needs one to four bytes."

	| size |
	size := shapes first size.
	^ CELRange from: size smallest to: size largest * 4
]

{ #category : 'numbers' }
CELConversionLibrary >> intFromDouble: aFloat [
	"The limits themselves are refused, because a double cannot tell them from their neighbours."

	<cel: 'int(double) -> int'>
	^ (aFloat isFinite and: [ aFloat abs < 9223372036854775808.0 ])
		  ifTrue: [ aFloat truncated ]
		  ifFalse: [ CELFailure overflow: CELType int ]
]

{ #category : 'time' }
CELConversionLibrary >> intFromDuration: aDuration [
	"Answer nanoseconds, as cel-go does. The specification has no such conversion."

	<cel: 'int(duration) -> int'>
	^ aDuration asNanoSeconds checkedAsCELInt
]

{ #category : 'numbers' }
CELConversionLibrary >> intFromString: aString [

	<cel: 'int(string) -> int' cost: #textCost:>
	| digits |
	digits := (aString isNotEmpty and: [ '+-' includes: aString first ])
		          ifTrue: [ aString allButFirst ]
		          ifFalse: [ aString ].
	(self areDigits: digits) ifFalse: [ ^ self cannotConvert: aString to: CELType int ].
	digits size > 1000 ifTrue: [ ^ CELFailure overflow: CELType int ].
	^ (aString first = $-
		   ifTrue: [ digits asInteger negated ]
		   ifFalse: [ digits asInteger ]) checkedAsCELInt
]

{ #category : 'time' }
CELConversionLibrary >> intFromTimestamp: aDateAndTime [
	"Answer the seconds since the beginning of 1970."

	<cel: 'int(timestamp) -> int'>
	^ (CELTimestampFormat nanosecondsOf: aDateAndTime) // 1000000000
]

{ #category : 'numbers' }
CELConversionLibrary >> intFromUint: anUnsigned [

	<cel: 'int(uint) -> int'>
	^ anUnsigned value checkedAsCELInt
]

{ #category : 'size rules' }
CELConversionLibrary >> numberSize: shapes [
	"No number, boolean or time needs more characters."

	^ CELRange from: 1 to: 40
]

{ #category : 'costs' }
CELConversionLibrary >> one: sizes [

	^ 1
]

{ #category : 'converting' }
CELConversionLibrary >> same: aValue [

	<cel: 'int(int) -> int'>
	<cel: 'uint(uint) -> uint'>
	<cel: 'double(double) -> double'>
	<cel: 'bool(bool) -> bool'>
	<cel: 'string(string) -> string' cost: nil size: #firstSize:>
	<cel: 'bytes(bytes) -> bytes' cost: nil size: #firstSize:>
	<cel: 'timestamp(timestamp) -> timestamp'>
	<cel: 'duration(duration) -> duration'>
	<cel: 'dyn(~A) -> dyn'>
	^ aValue
]

{ #category : 'texts' }
CELConversionLibrary >> stringFromBool: aBoolean [

	<cel: 'string(bool) -> string' cost: #one: size: #numberSize:>
	^ aBoolean printString
]

{ #category : 'texts' }
CELConversionLibrary >> stringFromBytes: aByteArray [

	<cel: 'string(bytes) -> string' cost: #textCost: size: #decodedSize:>
	^ (CELUTF8 decode: aByteArray) ifNil: [ CELFailure kind: #invalidArgument message: 'The bytes are not valid UTF-8' ]
]

{ #category : 'texts' }
CELConversionLibrary >> stringFromDouble: aFloat [

	<cel: 'string(double) -> string' cost: #conversionCost: size: #numberSize:>
	^ CELDoubleFormat textOf: aFloat
]

{ #category : 'texts' }
CELConversionLibrary >> stringFromDuration: aDuration [

	<cel: 'string(duration) -> string' cost: #conversionCost: size: #numberSize:>
	^ CELDurationFormat textOf: aDuration
]

{ #category : 'texts' }
CELConversionLibrary >> stringFromInteger: aNumber [

	<cel: 'string(int) -> string' cost: #one: size: #numberSize:>
	<cel: 'string(uint) -> string' cost: #one: size: #numberSize:>
	^ aNumber celNumber printString
]

{ #category : 'texts' }
CELConversionLibrary >> stringFromTimestamp: aDateAndTime [

	<cel: 'string(timestamp) -> string' cost: #conversionCost: size: #numberSize:>
	^ CELTimestampFormat textOf: aDateAndTime
]

{ #category : 'time' }
CELConversionLibrary >> timestampFromInt: anInteger [

	<cel: 'timestamp(int) -> timestamp'>
	^ CELTimestampFormat fromNanoseconds: anInteger * 1000000000
]

{ #category : 'time' }
CELConversionLibrary >> timestampFromString: aString [

	<cel: 'timestamp(string) -> timestamp' cost: #conversionCost:>
	^ (CELTimestampFormat read: aString) ifNil: [ self cannotConvert: aString to: CELType timestamp ]
]

{ #category : 'numbers' }
CELConversionLibrary >> uintFromDouble: aFloat [

	<cel: 'uint(double) -> uint'>
	^ (aFloat isFinite and: [ aFloat >= 0.0 and: [ aFloat < 18446744073709551616.0 ] ])
		  ifTrue: [ CELUnsigned value: aFloat truncated ]
		  ifFalse: [ CELFailure overflow: CELType uint ]
]

{ #category : 'numbers' }
CELConversionLibrary >> uintFromInt: anInteger [

	<cel: 'uint(int) -> uint'>
	^ anInteger checkedAsCELUint
]

{ #category : 'numbers' }
CELConversionLibrary >> uintFromString: aString [

	<cel: 'uint(string) -> uint' cost: #textCost:>
	(self areDigits: aString) ifFalse: [ ^ self cannotConvert: aString to: CELType uint ].
	aString size > 1000 ifTrue: [ ^ CELFailure overflow: CELType uint ].
	^ aString asInteger checkedAsCELUint
]
