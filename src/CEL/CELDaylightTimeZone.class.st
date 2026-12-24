"
I am a time zone whose time changes twice every year, in the form of POSIX such as `CET-1CEST,M3.5.0,M10.5.0/3`.

```smalltalk
(CELDaylightTimeZone fromString: 'CET-1CEST,M3.5.0,M10.5.0/3') offsetAt: 1719792000 ""7200""
```
"
Class {
	#name : 'CELDaylightTimeZone',
	#superclass : 'CELTimeZone',
	#instVars : [
		'standardOffset',
		'daylightOffset',
		'start',
		'end'
	],
	#category : 'CEL-Library',
	#package : 'CEL',
	#tag : 'Library'
}

{ #category : 'instance creation' }
CELDaylightTimeZone class >> fromString: aString [
	"Answer nil if I cannot read the text."

	| stream standard daylight parts |
	parts := $, split: aString.
	stream := parts first readStream.
	standard := self readOffsetFrom: stream.
	standard ifNil: [ ^ nil ].
	stream atEnd ifTrue: [ ^ CELFixedTimeZone offset: standard ].
	parts size = 3 ifFalse: [ ^ nil ].
	daylight := (self skipNameIn: stream)
		            ifTrue: [
				            stream atEnd
					            ifTrue: [ standard + 3600 ]
					            ifFalse: [ (CELYearlyInstant readTimeFrom: stream) negated ] ]
		            ifFalse: [ ^ nil ].
	^ self new
		  setStandard: standard
		  daylight: daylight
		  start: (CELYearlyInstant fromString: parts second)
		  end: (CELYearlyInstant fromString: parts third)
]

{ #category : 'private' }
CELDaylightTimeZone class >> readOffsetFrom: aStream [
	"Read a name and an offset. POSIX counts to the west, and so the other way round."

	^ (self skipNameIn: aStream) ifTrue: [ (CELYearlyInstant readTimeFrom: aStream) negated ]
]

{ #category : 'private' }
CELDaylightTimeZone class >> skipNameIn: aStream [
	"Skip a name such as `CET` or `<+03>` and answer whether there was one."

	| start |
	start := aStream position.
	(aStream peekFor: $<)
		ifTrue: [ aStream skipTo: $> ]
		ifFalse: [ [ aStream atEnd not and: [ aStream peek isLetter ] ] whileTrue: [ aStream next ] ].
	^ aStream position > start
]

{ #category : 'accessing' }
CELDaylightTimeZone >> offsetAt: anInteger [

	| year startOfDaylight endOfDaylight isDaylight |
	year := (DateAndTime unixEpoch + (Duration seconds: anInteger + standardOffset)) year.
	startOfDaylight := (start secondsInYear: year) - standardOffset.
	endOfDaylight := (end secondsInYear: year) - daylightOffset.
	isDaylight := startOfDaylight < endOfDaylight
		              ifTrue: [ anInteger >= startOfDaylight and: [ anInteger < endOfDaylight ] ]
		              ifFalse: [ anInteger >= startOfDaylight or: [ anInteger < endOfDaylight ] ].
	^ isDaylight
		  ifTrue: [ daylightOffset ]
		  ifFalse: [ standardOffset ]
]

{ #category : 'initialization' }
CELDaylightTimeZone >> setStandard: anInteger daylight: anotherInteger start: aStart end: anEnd [

	standardOffset := anInteger.
	daylightOffset := anotherInteger.
	start := aStart.
	end := anEnd
]
