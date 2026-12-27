"
I make the text of `""%s is %d"".format([name, age])`, as cel-spec describes it in doc/extensions/strings.md. My conversions are `s` for any value, `d` `f` `e` for numbers, and `x` `X` `o` `b` for whole numbers in another base.

```
CELFormatter format: '%s: %.2f' with: { 'Pi'. Float pi } in: (CELRun of: CELEnvironment new bindings: Dictionary new limit: 1000). ""'Pi: 3.14'""
```

I answer a CELFailure when the text or a value is wrong. I count each character that I write, because a small value can be in a list many times.
"
Class {
	#name : 'CELFormatter',
	#superclass : 'Object',
	#instVars : [
		'run',
		'result',
		'arguments',
		'argumentIndex',
		'fail'
	],
	#classInstVars : [
		'conversions'
	],
	#category : 'CEL-Library',
	#package : 'CEL',
	#tag : 'Library'
}

{ #category : 'accessing' }
CELFormatter class >> conversions [
	"The methods that write a value, by the character of the conversion."

	^ conversions ifNil: [
			  conversions := Dictionary newFromPairs:
				                 { $s. #writeText:. $d. #writeDecimal:. $f. #writeFixed:precision:. $e. #writeScientific:precision:.
				                 $x. #writeHexadecimal:. $X. #writeUppercaseHexadecimal:. $o. #writeOctal:. $b. #writeBinary: } ]
]

{ #category : 'formatting' }
CELFormatter class >> format: aString with: aCollection in: aRun [

	^ self new
		  setArguments: aCollection run: aRun;
		  format: aString
]

{ #category : 'accessing' }
CELFormatter class >> maximumPrecision [

	^ 100
]

{ #category : 'class initialization' }
CELFormatter class >> reset [
	"See CEL class>>#reset."

	conversions := nil
]

{ #category : 'errors' }
CELFormatter >> conversion: aCharacter cannotTake: aValue [

	self fail: ('The conversion "{1}" cannot take a value of type "{2}"' format: {
				 aCharacter asString.
				 aValue celType runtimeName })
]

{ #category : 'formatting' }
CELFormatter >> convertFrom: aStream [
	"What comes after a percent sign."

	| precision character selector |
	(aStream peekFor: $%) ifTrue: [ ^ result nextPut: $% ].
	precision := (aStream peekFor: $.)
		             ifTrue: [ self readPrecisionFrom: aStream ]
		             ifFalse: [ 6 ].
	character := aStream next ifNil: [ ^ self fail: 'The text of a format ends after a percent sign' ].
	selector := self class conversions
		            at: character
		            ifAbsent: [ ^ self fail: ('A format has no conversion "{1}"' format: { character asString }) ].
	self perform: selector withEnoughArguments: {
			self nextArgument.
			precision }
]

{ #category : 'calculating' }
CELFormatter >> exponentOf: aNumber [
	"Answer the power of ten of the first digit."

	| exponent |
	aNumber = 0 ifTrue: [ ^ 0 ].
	exponent := aNumber >= 1
		            ifTrue: [ aNumber floor numberOfDigits - 1 ]
		            ifFalse: [ (1 / aNumber) ceiling numberOfDigits negated + 1 ].
	^ (10 raisedTo: exponent) > aNumber
		  ifTrue: [ exponent - 1 ]
		  ifFalse: [ exponent ]
]

{ #category : 'errors' }
CELFormatter >> fail: aString [

	^ fail value: (CELFailure kind: #invalidArgument message: aString)
]

{ #category : 'formatting' }
CELFormatter >> format: aString [

	fail := [ :failure | ^ failure ].
	^ String new: aString size streamContents: [ :stream |
			  | input |
			  result := stream.
			  input := aString readStream.
			  [ input atEnd ] whileFalse: [
					  | character |
					  character := input next.
					  character = $%
						  ifTrue: [ self convertFrom: input ]
						  ifFalse: [ stream nextPut: character ] ] ]
]

{ #category : 'testing' }
CELFormatter >> isNumber: aValue [

	^ (self isWhole: aValue) or: [ aValue celType == CELType double ]
]

{ #category : 'testing' }
CELFormatter >> isWhole: aValue [

	^ aValue celType == CELType int or: [ aValue celType == CELType uint ]
]

{ #category : 'formatting' }
CELFormatter >> nextArgument [

	argumentIndex := argumentIndex + 1.
	argumentIndex > arguments size ifTrue: [ self fail: 'A format has more conversions than values' ].
	^ run require: (arguments celElementAt: argumentIndex in: run)
]

{ #category : 'formatting' }
CELFormatter >> readPrecisionFrom: aStream [

	| digits |
	digits := CELDoubleFormat readDigitsFrom: aStream.
	(digits isEmpty or: [ digits size > 9 or: [ digits asInteger > self class maximumPrecision ] ]) ifTrue: [
		self fail: ('A precision is a number from 0 to {1}' format: { self class maximumPrecision }) ].
	^ digits asInteger
]

{ #category : 'calculating' }
CELFormatter >> rounded: aNumber [
	"A number that is halfway between two integers becomes the even one."

	| floor rest |
	floor := aNumber floor.
	rest := aNumber - floor * 2.
	^ (rest > 1 or: [ rest = 1 and: [ floor odd ] ])
		  ifTrue: [ floor + 1 ]
		  ifFalse: [ floor ]
]

{ #category : 'initialization' }
CELFormatter >> setArguments: aCollection run: aRun [

	arguments := aCollection.
	argumentIndex := 0.
	run := aRun
]

{ #category : 'writing' }
CELFormatter >> textOf: aValue [

	| saved |
	saved := result.
	^ [
		  String streamContents: [ :stream |
				  result := stream.
				  self writeText: aValue ] ] ensure: [ result := saved ]
]

{ #category : 'writing' }
CELFormatter >> write: aString [

	run spend: aString size + 9 // 10.
	result << aString
]

{ #category : 'writing' }
CELFormatter >> write: aValue as: aCharacter with: aBlock [
	"The block gets the exact positive number. Only a double can be something else than a number, or a zero with a sign."

	| number |
	(self isNumber: aValue) ifFalse: [ self conversion: aCharacter cannotTake: aValue ].
	number := aValue celNumber asFloat.
	number isFinite ifFalse: [ ^ self writeSpecial: number ].
	number signBit = 1 ifTrue: [ self write: '-' ].
	aBlock value: number abs asTrueFraction
]

{ #category : 'writing' }
CELFormatter >> writeBinary: aValue [

	aValue celType == CELType bool ifTrue: [ ^ self write: aValue asBit printString ].
	(self isWhole: aValue) ifFalse: [ self conversion: $b cannotTake: aValue ].
	self write: (aValue celNumber printStringBase: 2)
]

{ #category : 'writing' }
CELFormatter >> writeDecimal: aValue [

	(self isNumber: aValue) ifFalse: [ self conversion: $d cannotTake: aValue ].
	self writeText: aValue
]

{ #category : 'writing' }
CELFormatter >> writeDigits: anInteger fractionSize: aSize [

	| digits |
	digits := anInteger printStringPadded: aSize + 1.
	self write: (digits allButLast: aSize).
	aSize > 0 ifTrue: [
			self write: '.'.
			self write: (digits last: aSize) ]
]

{ #category : 'writing' }
CELFormatter >> writeDouble: aFloat [
	"All digits before the point, and no exponent."

	aFloat isFinite ifFalse: [ ^ self writeSpecial: aFloat ].
	aFloat signBit = 1 ifTrue: [ self write: '-' ].
	self write: (String streamContents: [ :stream |
			 CELDoubleFormat decimalOf: aFloat abs do: [ :digits :point | CELDoubleFormat writeDigits: digits point: point on: stream ] ])
]

{ #category : 'writing' }
CELFormatter >> writeExponent: anInteger [

	self write: (anInteger negative
			 ifTrue: [ 'e-' ]
			 ifFalse: [ 'e+' ]).
	self write: (anInteger abs printStringPadded: 2)
]

{ #category : 'writing' }
CELFormatter >> writeFixed: aValue precision: anInteger [

	self
		write: aValue
		as: $f
		with: [ :number | self writeDigits: (self rounded: number * (10 raisedTo: anInteger)) fractionSize: anInteger ]
]

{ #category : 'writing' }
CELFormatter >> writeHexadecimal: aValue [

	self writeHexadecimal: aValue with: [ :text | text asLowercase ]
]

{ #category : 'writing' }
CELFormatter >> writeHexadecimal: aValue with: aBlock [

	(self isWhole: aValue) ifTrue: [ ^ self write: (aBlock value: (aValue celNumber printStringBase: 16)) ].
	self write: (aBlock value: (aValue celType == CELType bytes
				  ifTrue: [ aValue hex ]
				  ifFalse: [
						  aValue celType == CELType string ifFalse: [ self conversion: $x cannotTake: aValue ].
						  aValue utf8Encoded hex ]) asUppercase)
]

{ #category : 'writing' }
CELFormatter >> writeList: aCollection [

	self write: '['.
	1 to: aCollection size do: [ :index |
			index > 1 ifTrue: [ self write: ', ' ].
			self writeText: (run require: (aCollection celElementAt: index in: run)) ].
	self write: ']'
]

{ #category : 'writing' }
CELFormatter >> writeMap: aMap [
	"The texts of the keys give the order."

	| entries |
	run spend: aMap size * aMap size highBit.
	entries := (aMap keysIn: run) collect: [ :key |
		           (self textOf: (run require: key)) -> (run require: (aMap at: key in: run ifAbsent: [ CELFailure noSuchKey ])) ].
	self write: '{'.
	(entries sorted: [ :one :other | one key <= other key ])
		do: [ :entry |
				self
					write: entry key;
					write: ': ';
					writeText: entry value ]
		separatedBy: [ self write: ', ' ].
	self write: '}'
]

{ #category : 'writing' }
CELFormatter >> writeOctal: aValue [

	(self isWhole: aValue) ifFalse: [ self conversion: $o cannotTake: aValue ].
	self write: (aValue celNumber printStringBase: 8)
]

{ #category : 'writing' }
CELFormatter >> writeScientific: aValue precision: anInteger [

	self write: aValue as: $e with: [ :number |
			| exponent digits |
			exponent := self exponentOf: number.
			digits := self rounded: number * (10 raisedTo: anInteger - exponent).
			digits = (10 raisedTo: anInteger + 1) ifTrue: [
					digits := digits // 10.
					exponent := exponent + 1 ].
			self writeDigits: digits fractionSize: anInteger.
			self writeExponent: exponent ]
]

{ #category : 'writing' }
CELFormatter >> writeSpecial: aFloat [

	aFloat isNaN ifTrue: [ ^ self write: 'NaN' ].
	self write: (aFloat negative
			 ifTrue: [ '-Infinity' ]
			 ifFalse: [ 'Infinity' ])
]

{ #category : 'writing' }
CELFormatter >> writeText: aValue [

	run spend: 1.
	aValue celWriteWith: self
]

{ #category : 'writing' }
CELFormatter >> writeUppercaseHexadecimal: aValue [

	self writeHexadecimal: aValue with: [ :text | text ]
]
