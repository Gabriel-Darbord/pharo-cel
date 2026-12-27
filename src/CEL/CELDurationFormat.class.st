"
I read lengths of time as the language Go writes them, and I write them in seconds.

```smalltalk
(CELDurationFormat read: '1h30m') asSeconds. ""5400""
CELDurationFormat read: '1 hour'. ""nil""
CELDurationFormat textOf: (CELDurationFormat read: '1h0.5s') ""'3600.5s'""
```
"
Class {
	#name : 'CELDurationFormat',
	#superclass : 'Object',
	#classInstVars : [
		'units'
	],
	#category : 'CEL-Library',
	#package : 'CEL',
	#tag : 'Library'
}

{ #category : 'converting' }
CELDurationFormat class >> fromNanoseconds: anInteger [

	^ anInteger abs > self maximum
		  ifTrue: [ CELFailure overflow: CELType duration ]
		  ifFalse: [ Duration nanoSeconds: anInteger ]
]

{ #category : 'accessing' }
CELDurationFormat class >> maximum [
	"The nanoseconds of the longest duration: about 10000 years."

	^ 315576000000999999999
]

{ #category : 'reading' }
CELDurationFormat class >> read: aString [
	"Answer a Duration, a failure if it is too long, or nil if the text is something else."

	| stream isNegative sum |
	aString size > 200 ifTrue: [ ^ nil ].
	stream := aString readStream.
	isNegative := (stream peekFor: $-) or: [
			              stream peekFor: $+.
			              false ].
	stream atEnd ifTrue: [ ^ nil ].
	(aString copyFrom: stream position + 1 to: aString size) = '0' ifTrue: [ ^ Duration zero ].
	sum := 0.
	[ stream atEnd ] whileFalse: [ sum := sum + ((self readPartFrom: stream) ifNil: [ ^ nil ]) ].
	^ self fromNanoseconds: (isNegative
			   ifTrue: [ sum negated ]
			   ifFalse: [ sum ])
]

{ #category : 'private - reading' }
CELDurationFormat class >> readDigitsFrom: aStream [

	^ String streamContents: [ :digits |
		  [ aStream atEnd not and: [ aStream peek between: $0 and: $9 ] ] whileTrue: [ digits nextPut: aStream next ] ]
]

{ #category : 'private - reading' }
CELDurationFormat class >> readPartFrom: aStream [
	"Read a number with its unit, such as `1.5h`, and answer nanoseconds."

	| whole fraction unit |
	whole := self readDigitsFrom: aStream.
	fraction := (aStream peekFor: $.)
		            ifTrue: [ self readDigitsFrom: aStream ]
		            ifFalse: [ '' ].
	(whole isEmpty and: [ fraction isEmpty ]) ifTrue: [ ^ nil ].
	unit := String streamContents: [ :stream |
		        [ aStream atEnd or: [ aStream peek = $. or: [ aStream peek between: $0 and: $9 ] ] ] whileFalse: [
			        stream nextPut: aStream next ] ].
	unit := self units at: unit ifAbsent: [ ^ nil ].
	^ (('0' , whole , fraction) asInteger * unit / (10 raisedTo: fraction size)) truncated
]

{ #category : 'class initialization' }
CELDurationFormat class >> reset [
	"See CEL class>>#reset."

	units := nil
]

{ #category : 'writing' }
CELDurationFormat class >> textOf: aDuration [

	| nanoseconds |
	nanoseconds := aDuration asNanoSeconds.
	^ String streamContents: [ :stream |
			  nanoseconds negative ifTrue: [ stream << '-' ].
			  stream print: nanoseconds abs // 1000000000.
			  CELTimestampFormat writeFraction: nanoseconds abs \\ 1000000000 on: stream.
			  stream << 's' ]
]

{ #category : 'reading' }
CELDurationFormat class >> units [
	"Nanoseconds by the name of a unit. There are two characters that look like the Greek letter for micro."

	^ units ifNil: [
			  units := Dictionary newFromPairs: {
					           'ns'.
					           1.
					           'us'.
					           1000.
					           ((Character value: 16rB5) asString , 's').
					           1000.
					           ((Character value: 16r3BC) asString , 's').
					           1000.
					           'ms'.
					           1000000.
					           's'.
					           1000000000.
					           'm'.
					           60000000000.
					           'h'.
					           3600000000000 } ]
]
