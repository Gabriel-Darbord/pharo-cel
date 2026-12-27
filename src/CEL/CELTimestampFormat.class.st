"
I read and write points in time as RFC 3339 says. I accept only what this standard allows, and years from 1 to 9999.

```smalltalk
(CELTimestampFormat read: '2024-02-29T12:00:00+02:00') asUTC hour. ""10""
CELTimestampFormat read: '2023-02-29T12:00:00Z'. ""nil""
CELTimestampFormat textOf: (CELTimestampFormat read: '2024-02-29T12:00:00.5+02:00') ""'2024-02-29T10:00:00.5Z'""
```
"
Class {
	#name : 'CELTimestampFormat',
	#superclass : 'Object',
	#category : 'CEL-Library',
	#package : 'CEL',
	#tag : 'Library'
}

{ #category : 'converting' }
CELTimestampFormat class >> fromNanoseconds: anInteger [
	"Answer the point in time so long after the beginning of 1970, or a failure when its year has not one to four digits."

	(anInteger between: self minimum * 1000000000 and: self maximum * 1000000000 + 999999999) ifFalse: [
		^ CELFailure overflow: CELType timestamp ].
	^ DateAndTime unixEpoch + (Duration nanoSeconds: anInteger)
]

{ #category : 'private - reading' }
CELTimestampFormat class >> isDay: aDay month: aMonth year: aYear [

	^ (aMonth between: 1 and: 12) and: [ aDay between: 1 and: (Month daysInMonth: aMonth forYear: aYear) ]
]

{ #category : 'accessing' }
CELTimestampFormat class >> maximum [
	"The seconds from 1970 to the last second of the year 9999."

	^ 253402300799
]

{ #category : 'accessing' }
CELTimestampFormat class >> minimum [
	"The seconds from 1970 to the beginning of the year 1."

	^ -62135596800
]

{ #category : 'converting' }
CELTimestampFormat class >> nanosecondsOf: aDateAndTime [

	^ (aDateAndTime - DateAndTime unixEpoch) asNanoSeconds
]

{ #category : 'writing' }
CELTimestampFormat class >> protobufTextOf: aString [
	"Inside of a message, Protobuf writes 3, 6 or 9 digits after the point: `1.500s` for `1.5s`. The argument is a time or a duration that I or CELDurationFormat wrote."

	| fraction |
	fraction := aString copyAfter: $..
	fraction ifEmpty: [ ^ aString ].
	^ String streamContents: [ :stream |
			  stream << aString allButLast.
			  stream next: 1 - fraction size \\ 3 put: $0.
			  stream nextPut: aString last ]
]

{ #category : 'reading' }
CELTimestampFormat class >> read: aString [
	"Answer a DateAndTime, or nil if the text is something else."

	| stream date time offset days |
	stream := aString readStream.
	date := self readNumbers: #( 4 2 2 ) separator: $- from: stream.
	date ifNil: [ ^ nil ].
	((stream peekFor: $T) or: [ stream peekFor: $t ]) ifFalse: [ ^ nil ].
	time := self readNumbers: #( 2 2 2 ) separator: $: from: stream.
	(time isNil or: [ time first > 23 or: [ time second > 59 or: [ time third > 59 ] ] ]) ifTrue: [ ^ nil ].
	time := time first * 60 + time second * 60 + time third * 1000000000 + ((self readFractionFrom: stream) ifNil: [ ^ nil ]).
	offset := (self readOffsetFrom: stream) ifNil: [ ^ nil ].
	(stream atEnd and: [ date first > 0 and: [ self isDay: date third month: date second year: date first ] ]) ifFalse: [ ^ nil ].
	days := (Date year: date first month: date second day: date third) julianDayNumber - 2440588.
	^ self fromNanoseconds: days * 86400 - offset * 1000000000 + time
]

{ #category : 'private - reading' }
CELTimestampFormat class >> readFractionFrom: aStream [
	"Answer nanoseconds. What is smaller is cut off."

	| digits |
	(aStream peekFor: $.) ifFalse: [ ^ 0 ].
	digits := String streamContents: [ :stream |
		          [ aStream atEnd not and: [ aStream peek between: $0 and: $9 ] ] whileTrue: [ stream nextPut: aStream next ] ].
	digits ifEmpty: [ ^ nil ].
	^ ((digits first: (digits size min: 9)) padRightTo: 9 with: $0) asInteger
]

{ #category : 'private - reading' }
CELTimestampFormat class >> readNumbers: sizes separator: aCharacter from: aStream [
	"Answer numbers of exactly so many digits with the character between them, or nil."

	^ sizes withIndexCollect: [ :size :index |
			  | digits |
			  (index = 1 or: [ aStream peekFor: aCharacter ]) ifFalse: [ ^ nil ].
			  digits := aStream next: size.
			  (digits size = size and: [ digits allSatisfy: [ :each | each between: $0 and: $9 ] ]) ifFalse: [ ^ nil ].
			  digits asInteger ]
]

{ #category : 'private - reading' }
CELTimestampFormat class >> readOffsetFrom: aStream [
	"Answer seconds."

	| isNegative numbers offset |
	((aStream peekFor: $Z) or: [ aStream peekFor: $z ]) ifTrue: [ ^ 0 ].
	isNegative := aStream peekFor: $-.
	(isNegative or: [ aStream peekFor: $+ ]) ifFalse: [ ^ nil ].
	numbers := self readNumbers: #( 2 2 ) separator: $: from: aStream.
	(numbers isNil or: [ numbers first > 23 or: [ numbers second > 59 ] ]) ifTrue: [ ^ nil ].
	offset := numbers first * 60 + numbers second * 60.
	^ isNegative
		  ifTrue: [ offset negated ]
		  ifFalse: [ offset ]
]

{ #category : 'writing' }
CELTimestampFormat class >> textOf: aDateAndTime [

	| nanoseconds moment fraction |
	nanoseconds := self nanosecondsOf: aDateAndTime.
	moment := DateAndTime unixEpoch + (Duration nanoSeconds: nanoseconds).
	fraction := nanoseconds \\ 1000000000.
	^ String streamContents: [ :stream |
			  moment year
				  printOn: stream
				  base: 10
				  length: 4
				  padded: true.
			  self write: moment month after: $- on: stream.
			  self write: moment dayOfMonth after: $- on: stream.
			  self write: moment hour after: $T on: stream.
			  self write: moment minute after: $: on: stream.
			  self write: moment second after: $: on: stream.
			  self writeFraction: fraction on: stream.
			  stream << 'Z' ]
]

{ #category : 'private - writing' }
CELTimestampFormat class >> write: anInteger after: aCharacter on: aStream [

	aStream nextPut: aCharacter.
	anInteger
		printOn: aStream
		base: 10
		length: 2
		padded: true
]

{ #category : 'writing' }
CELTimestampFormat class >> writeFraction: nanoseconds on: aStream [
	"Write as many digits as are needed."

	nanoseconds = 0 ifTrue: [ ^ self ].
	aStream
		<< '.';
		<< ((nanoseconds printPaddedWith: $0 to: 9) trimRight: [ :digit | digit = $0 ])
]
