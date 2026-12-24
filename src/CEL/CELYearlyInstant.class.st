"
I am a moment of every year, such as the last Sunday of March at two o'clock, in the form of POSIX: `M3.5.0/2`.

```smalltalk
(CELYearlyInstant fromString: 'M3.5.0/2') secondsInYear: 2024 ""1711850400""
```
"
Class {
	#name : 'CELYearlyInstant',
	#superclass : 'Object',
	#instVars : [
		'kind',
		'month',
		'week',
		'day',
		'seconds'
	],
	#category : 'CEL-Library',
	#package : 'CEL',
	#tag : 'Library'
}

{ #category : 'instance creation' }
CELYearlyInstant class >> fromString: aString [
	"The text is `M3.5.0/2` for a week day, `J60` for a day that is counted without 29 February, or `59` for a day counted from 0."

	| parts seconds numbers |
	parts := $/ split: aString.
	seconds := parts size > 1
		           ifTrue: [ self readTimeFrom: parts second readStream ]
		           ifFalse: [ 7200 ].
	parts first first = $M ifFalse: [
			^ self new
				  setKind: (parts first first = $J
						   ifTrue: [ #dayWithoutLeapDay ]
						   ifFalse: [ #day ])
				  day: (parts first select: [ :each | each isDigit ]) asInteger
				  seconds: seconds ].
	numbers := ($. split: parts first allButFirst) collect: [ :each | each asInteger ].
	^ self new
		  setMonth: numbers first
		  week: numbers second
		  day: numbers third
		  seconds: seconds
]

{ #category : 'reading' }
CELYearlyInstant class >> readNumberFrom: aStream [

	| number |
	number := 0.
	[ aStream atEnd not and: [ aStream peek isDigit ] ] whileTrue: [ number := number * 10 + aStream next digitValue ].
	^ number
]

{ #category : 'reading' }
CELYearlyInstant class >> readTimeFrom: aStream [
	"Read a time such as `-2:30` and answer seconds."

	| isNegative seconds |
	isNegative := (aStream peekFor: $-) or: [
			              aStream peekFor: $+.
			              false ].
	seconds := 0.
	#( 3600 60 1 ) do: [ :unit |
			seconds := seconds + ((self readNumberFrom: aStream) * unit).
			aStream peekFor: $: ].
	^ isNegative
		  ifTrue: [ seconds negated ]
		  ifFalse: [ seconds ]
]

{ #category : 'private' }
CELYearlyInstant >> dayInYear: aYear [
	"Answer the number of days from the first of January to me."

	kind = #day ifTrue: [ ^ day ].
	kind = #dayWithoutLeapDay ifTrue: [
			^ (day > 59 and: [ Year isLeapYear: aYear ])
				  ifTrue: [ day ]
				  ifFalse: [ day - 1 ] ].
	^ self weekDayInYear: aYear
]

{ #category : 'accessing' }
CELYearlyInstant >> secondsInYear: aYear [
	"Answer the seconds from 1970 to me in the year, on the clock of the place."

	^ (Date year: aYear month: 1 day: 1) julianDayNumber - 2440588 + (self dayInYear: aYear) * 86400 + seconds
]

{ #category : 'initialization' }
CELYearlyInstant >> setKind: aSymbol day: anInteger seconds: aNumber [

	kind := aSymbol.
	day := anInteger.
	seconds := aNumber
]

{ #category : 'initialization' }
CELYearlyInstant >> setMonth: aMonth week: aWeek day: anInteger seconds: aNumber [

	self setKind: #weekDay day: anInteger seconds: aNumber.
	month := aMonth.
	week := aWeek
]

{ #category : 'private' }
CELYearlyInstant >> weekDayInYear: aYear [
	"The week 5 is the last one of the month that has this day."

	| first dayOfMonth |
	first := Date year: aYear month: month day: 1.
	dayOfMonth := day - (first dayOfWeek - 1) \\ 7 + 1 + (week - 1 * 7).
	[ dayOfMonth > (Month daysInMonth: month forYear: aYear) ] whileTrue: [ dayOfMonth := dayOfMonth - 7 ].
	^ first dayOfYear + dayOfMonth - 2
]
