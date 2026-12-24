"
I read and write doubles as texts, on my class side.

I write the shortest digits that give the same double again, in the form that cel-go gives, which is `%g` of Go: with an exponent when it is less than -4 or more than 5.

I read in a time that the length of the text bounds. The exponent `1e999999999` makes no large number first.

```smalltalk
CELDoubleFormat textOf: 1.5e30. ""'1.5e+30'""
CELDoubleFormat read: '25e-1'. ""2.5""
CELDoubleFormat read: '1e999'. ""Float infinity""
CELDoubleFormat read: 'ten'. ""nil""
```
"
Class {
	#name : 'CELDoubleFormat',
	#superclass : 'Object',
	#category : 'CEL-Values',
	#package : 'CEL',
	#tag : 'Values'
}

{ #category : 'private - writing' }
CELDoubleFormat class >> decimalOf: aFloat do: aBlock [
	"Give the shortest digits that stand for the double, without a zero at either end, and the place of the decimal point: the value is 0.digits * 10^point."

	| text mantissa exponent point digits |
	aFloat = 0.0 ifTrue: [ ^ aBlock value: '0' value: 1 ].
	text := aFloat printString.
	mantissa := text copyUpTo: $e.
	exponent := mantissa size = text size
		            ifTrue: [ 0 ]
		            ifFalse: [ (text copyAfter: $e) asInteger ].
	point := mantissa indexOf: $. ifAbsent: [ mantissa size + 1 ].
	digits := mantissa copyWithout: $..
	point := point - 1 + exponent.
	[ digits first = $0 ] whileTrue: [
			digits := digits allButFirst.
			point := point - 1 ].
	aBlock value: (digits trimRight: [ :digit | digit = $0 ]) value: point
]

{ #category : 'reading' }
CELDoubleFormat class >> read: aString [
	"Answer the double nearest to the decimal number, or nil if the text is something else. A number that is too large gives an infinity."

	| stream isNegative magnitude |
	stream := aString readStream.
	isNegative := (stream peekFor: $-) or: [
			              stream peekFor: $+.
			              false ].
	magnitude := (self readWord: stream upToEnd) ifNil: [ ^ nil ].
	^ isNegative
		  ifTrue: [ magnitude negated ]
		  ifFalse: [ magnitude ]
]

{ #category : 'private - reading' }
CELDoubleFormat class >> readDigitsFrom: aStream [

	^ String streamContents: [ :digits |
		  [ aStream atEnd not and: [ aStream peek between: $0 and: $9 ] ] whileTrue: [ digits nextPut: aStream next ] ]
]

{ #category : 'private - reading' }
CELDoubleFormat class >> readExponentFrom: aStream [
	"An exponent of more than nine digits is as good as one of nine: the text is never long enough to bring the number back."

	| isNegative digits exponent |
	isNegative := (aStream peekFor: $-) or: [
			              aStream peekFor: $+.
			              false ].
	digits := self readDigitsFrom: aStream.
	digits ifEmpty: [ ^ nil ].
	digits := digits trimLeft: [ :digit | digit = $0 ].
	exponent := digits size > 9
		            ifTrue: [ 999999999 ]
		            ifFalse: [ digits ifEmpty: [ 0 ] ifNotEmpty: [ digits asInteger ] ].
	^ isNegative
		  ifTrue: [ exponent negated ]
		  ifFalse: [ exponent ]
]

{ #category : 'private - reading' }
CELDoubleFormat class >> readMagnitude: aStream [

	| whole fraction exponent |
	whole := self readDigitsFrom: aStream.
	fraction := (aStream peekFor: $.)
		            ifTrue: [ self readDigitsFrom: aStream ]
		            ifFalse: [ '' ].
	(whole isEmpty and: [ fraction isEmpty ]) ifTrue: [ ^ nil ].
	exponent := 0.
	(aStream peek == $e or: [ aStream peek == $E ]) ifTrue: [
			aStream next.
			exponent := (self readExponentFrom: aStream) ifNil: [ ^ nil ] ].
	aStream atEnd ifFalse: [ ^ nil ].
	^ self valueOfDigits: whole , fraction exponent: exponent - fraction size
]

{ #category : 'private - reading' }
CELDoubleFormat class >> readWord: aString [
	"Go also reads the names of the values that are no number, in any case."

	| word |
	(aString isNotEmpty and: [ aString first isLetter ]) ifFalse: [ ^ self readMagnitude: aString readStream ].
	aString size > 8 ifTrue: [ ^ nil ].
	word := aString asLowercase.
	(#( 'inf' 'infinity' ) includes: word) ifTrue: [ ^ Float infinity ].
	^ word = 'nan'
		  ifTrue: [ Float nan ]
		  ifFalse: [ nil ]
]

{ #category : 'writing' }
CELDoubleFormat class >> textOf: aFloat [

	^ String streamContents: [ :stream | self write: aFloat on: stream ]
]

{ #category : 'private - reading' }
CELDoubleFormat class >> valueOfDigits: aString exponent: anInteger [
	"The first 800 digits decide how the number is rounded. Of the others, it only matters whether one of them is not zero."

	| digits exponent |
	digits := aString trimLeft: [ :digit | digit = $0 ].
	digits ifEmpty: [ ^ 0.0 ].
	exponent := anInteger.
	digits size > 800 ifTrue: [
			exponent := exponent + digits size - 801.
			digits := (digits first: 800) , (((digits allButFirst: 800) allSatisfy: [ :digit | digit = $0 ])
				           ifTrue: [ '0' ]
				           ifFalse: [ '1' ]) ].
	digits size + exponent > 310 ifTrue: [ ^ Float infinity ].
	digits size + exponent < -330 ifTrue: [ ^ 0.0 ].
	^ exponent negative
		  ifTrue: [ (digits asInteger / (10 raisedTo: exponent negated)) asFloat ]
		  ifFalse: [ (digits asInteger * (10 raisedTo: exponent)) asFloat ]
]

{ #category : 'writing' }
CELDoubleFormat class >> write: aFloat on: aStream [

	aFloat isNaN ifTrue: [ ^ aStream << 'NaN' ].
	aFloat isInfinite ifTrue: [
			^ aStream << (aFloat negative
				   ifTrue: [ '-Inf' ]
				   ifFalse: [ '+Inf' ]) ].
	aFloat sign = -1 | (aFloat = 0.0 and: [ aFloat asIEEE64BitWord ~= 0 ]) ifTrue: [ aStream << '-' ].
	self decimalOf: aFloat abs do: [ :digits :point |
			(point between: -3 and: 6)
				ifTrue: [ self writeDigits: digits point: point on: aStream ]
				ifFalse: [ self writeScientificDigits: digits point: point on: aStream ] ]
]

{ #category : 'private - writing' }
CELDoubleFormat class >> writeDigits: digits point: point on: aStream [

	point <= 0 ifTrue: [
			aStream << '0.'.
			aStream next: point negated put: $0.
			^ aStream << digits ].
	digits size <= point ifTrue: [
			aStream << digits.
			^ aStream next: point - digits size put: $0 ].
	aStream
		<< (digits first: point);
		<< '.';
		<< (digits allButFirst: point)
]

{ #category : 'private - writing' }
CELDoubleFormat class >> writeScientificDigits: digits point: point on: aStream [

	| exponent |
	exponent := point - 1.
	aStream nextPut: digits first.
	digits size > 1 ifTrue: [
			aStream
				<< '.';
				<< digits allButFirst ].
	aStream << (exponent negative
		 ifTrue: [ 'e-' ]
		 ifFalse: [ 'e+' ]).
	exponent abs
		printOn: aStream
		base: 10
		length: 2
		padded: true
]
