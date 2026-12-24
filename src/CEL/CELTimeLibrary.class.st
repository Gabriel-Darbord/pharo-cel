"
I have the functions and operators on points in time (timestamps, which are instances of DateAndTime) and on lengths of time (durations, instances of Duration).

```smalltalk
CEL evaluate: 'timestamp(""2024-02-28T00:00:00Z"") + duration(""24h"") == timestamp(""2024-02-29T00:00:00Z"")'. ""true""
CEL evaluate: 'timestamp(""2024-02-28T23:00:00Z"").getDate(""+02:00"")' ""29""
```
"
Class {
	#name : 'CELTimeLibrary',
	#superclass : 'CELLibrary',
	#category : 'CEL-Library',
	#package : 'CEL',
	#tag : 'Library'
}

{ #category : 'private' }
CELTimeLibrary >> at: aDateAndTime in: aString do: aBlock [
	"Evaluate the block with the point in time that has in UTC the date and the time of the place."

	| zone nanoseconds offset |
	zone := CELTimeZone named: aString.
	zone ifNil: [ ^ CELFailure kind: #invalidArgument message: ('There is no time zone "{1}"' format: { (aString contractTo: 50) }) ].
	nanoseconds := CELTimestampFormat nanosecondsOf: aDateAndTime.
	offset := zone offsetAt: nanoseconds // 1000000000.
	^ aBlock value: DateAndTime unixEpoch + (Duration nanoSeconds: nanoseconds + (offset * 1000000000))
]

{ #category : 'calendar' }
CELTimeLibrary >> dateOf: aDateAndTime [

	<cel: 'timestamp.getDate() -> int'>
	^ aDateAndTime asUTC dayOfMonth
]

{ #category : 'calendar' }
CELTimeLibrary >> dateOf: aDateAndTime in: aZone [

	<cel: 'timestamp.getDate(string) -> int' cost: #zoneCost:>
	^ self at: aDateAndTime in: aZone do: [ :time | self dateOf: time ]
]

{ #category : 'calendar' }
CELTimeLibrary >> dayOfMonthOf: aDateAndTime [
	"The first of the month is 0. In getDate() it is 1."

	<cel: 'timestamp.getDayOfMonth() -> int'>
	^ aDateAndTime asUTC dayOfMonth - 1
]

{ #category : 'calendar' }
CELTimeLibrary >> dayOfMonthOf: aDateAndTime in: aZone [

	<cel: 'timestamp.getDayOfMonth(string) -> int' cost: #zoneCost:>
	^ self at: aDateAndTime in: aZone do: [ :time | self dayOfMonthOf: time ]
]

{ #category : 'calendar' }
CELTimeLibrary >> dayOfWeekOf: aDateAndTime [
	"Sunday is 0."

	<cel: 'timestamp.getDayOfWeek() -> int'>
	^ aDateAndTime asUTC dayOfWeek - 1
]

{ #category : 'calendar' }
CELTimeLibrary >> dayOfWeekOf: aDateAndTime in: aZone [

	<cel: 'timestamp.getDayOfWeek(string) -> int' cost: #zoneCost:>
	^ self at: aDateAndTime in: aZone do: [ :time | self dayOfWeekOf: time ]
]

{ #category : 'calendar' }
CELTimeLibrary >> dayOfYearOf: aDateAndTime [
	"The first of January is 0."

	<cel: 'timestamp.getDayOfYear() -> int'>
	^ aDateAndTime asUTC dayOfYear - 1
]

{ #category : 'calendar' }
CELTimeLibrary >> dayOfYearOf: aDateAndTime in: aZone [

	<cel: 'timestamp.getDayOfYear(string) -> int' cost: #zoneCost:>
	^ self at: aDateAndTime in: aZone do: [ :time | self dayOfYearOf: time ]
]

{ #category : 'arithmetic' }
CELTimeLibrary >> duration: aDuration minus: anotherDuration [

	<cel: '_-_(duration, duration) -> duration'>
	^ CELDurationFormat fromNanoseconds: aDuration asNanoSeconds - anotherDuration asNanoSeconds
]

{ #category : 'arithmetic' }
CELTimeLibrary >> duration: aDuration plus: anotherDuration [

	<cel: '_+_(duration, duration) -> duration'>
	^ CELDurationFormat fromNanoseconds: aDuration asNanoSeconds + anotherDuration asNanoSeconds
]

{ #category : 'arithmetic' }
CELTimeLibrary >> duration: aDuration plusTimestamp: aDateAndTime [

	<cel: '_+_(duration, timestamp) -> timestamp'>
	^ self timestamp: aDateAndTime plus: aDuration
]

{ #category : 'durations' }
CELTimeLibrary >> hoursIn: aDuration [

	<cel: 'duration.getHours() -> int'>
	^ aDuration asNanoSeconds quo: 3600000000000
]

{ #category : 'clock' }
CELTimeLibrary >> hoursOf: aDateAndTime [

	<cel: 'timestamp.getHours() -> int'>
	^ aDateAndTime asUTC hour
]

{ #category : 'clock' }
CELTimeLibrary >> hoursOf: aDateAndTime in: aZone [

	<cel: 'timestamp.getHours(string) -> int' cost: #zoneCost:>
	^ self at: aDateAndTime in: aZone do: [ :time | self hoursOf: time ]
]

{ #category : 'durations' }
CELTimeLibrary >> millisecondsIn: aDuration [
	"Answer only the part below a second, as the specification says."

	<cel: 'duration.getMilliseconds() -> int'>
	^ (aDuration asNanoSeconds rem: 1000000000) quo: 1000000
]

{ #category : 'clock' }
CELTimeLibrary >> millisecondsOf: aDateAndTime [

	<cel: 'timestamp.getMilliseconds() -> int'>
	^ aDateAndTime nanoSecond // 1000000
]

{ #category : 'clock' }
CELTimeLibrary >> millisecondsOf: aDateAndTime in: aZone [

	<cel: 'timestamp.getMilliseconds(string) -> int' cost: #zoneCost:>
	^ self at: aDateAndTime in: aZone do: [ :time | self millisecondsOf: time ]
]

{ #category : 'durations' }
CELTimeLibrary >> minutesIn: aDuration [

	<cel: 'duration.getMinutes() -> int'>
	^ aDuration asNanoSeconds quo: 60000000000
]

{ #category : 'clock' }
CELTimeLibrary >> minutesOf: aDateAndTime [

	<cel: 'timestamp.getMinutes() -> int'>
	^ aDateAndTime asUTC minute
]

{ #category : 'clock' }
CELTimeLibrary >> minutesOf: aDateAndTime in: aZone [

	<cel: 'timestamp.getMinutes(string) -> int' cost: #zoneCost:>
	^ self at: aDateAndTime in: aZone do: [ :time | self minutesOf: time ]
]

{ #category : 'calendar' }
CELTimeLibrary >> monthOf: aDateAndTime [
	"January is 0."

	<cel: 'timestamp.getMonth() -> int'>
	^ aDateAndTime asUTC month - 1
]

{ #category : 'calendar' }
CELTimeLibrary >> monthOf: aDateAndTime in: aZone [

	<cel: 'timestamp.getMonth(string) -> int' cost: #zoneCost:>
	^ self at: aDateAndTime in: aZone do: [ :time | self monthOf: time ]
]

{ #category : 'durations' }
CELTimeLibrary >> secondsIn: aDuration [

	<cel: 'duration.getSeconds() -> int'>
	^ aDuration asNanoSeconds quo: 1000000000
]

{ #category : 'clock' }
CELTimeLibrary >> secondsOf: aDateAndTime [

	<cel: 'timestamp.getSeconds() -> int'>
	^ aDateAndTime asUTC second
]

{ #category : 'clock' }
CELTimeLibrary >> secondsOf: aDateAndTime in: aZone [

	<cel: 'timestamp.getSeconds(string) -> int' cost: #zoneCost:>
	^ self at: aDateAndTime in: aZone do: [ :time | self secondsOf: time ]
]

{ #category : 'arithmetic' }
CELTimeLibrary >> timestamp: aDateAndTime minus: aDuration [

	<cel: '_-_(timestamp, duration) -> timestamp'>
	^ CELTimestampFormat fromNanoseconds: (CELTimestampFormat nanosecondsOf: aDateAndTime) - aDuration asNanoSeconds
]

{ #category : 'arithmetic' }
CELTimeLibrary >> timestamp: aDateAndTime minusTimestamp: anotherDateAndTime [

	<cel: '_-_(timestamp, timestamp) -> duration'>
	^ CELDurationFormat fromNanoseconds: (aDateAndTime - anotherDateAndTime) asNanoSeconds
]

{ #category : 'arithmetic' }
CELTimeLibrary >> timestamp: aDateAndTime plus: aDuration [

	<cel: '_+_(timestamp, duration) -> timestamp'>
	^ CELTimestampFormat fromNanoseconds: (CELTimestampFormat nanosecondsOf: aDateAndTime) + aDuration asNanoSeconds
]

{ #category : 'calendar' }
CELTimeLibrary >> yearOf: aDateAndTime [

	<cel: 'timestamp.getFullYear() -> int'>
	^ aDateAndTime asUTC year
]

{ #category : 'calendar' }
CELTimeLibrary >> yearOf: aDateAndTime in: aZone [

	<cel: 'timestamp.getFullYear(string) -> int' cost: #zoneCost:>
	^ self at: aDateAndTime in: aZone do: [ :time | self yearOf: time ]
]

{ #category : 'costs' }
CELTimeLibrary >> zoneCost: sizes [
	"The cost of finding the time zone, whose name is the second argument, and of asking it for the time."

	^ sizes second * 0.1 + 5
]
