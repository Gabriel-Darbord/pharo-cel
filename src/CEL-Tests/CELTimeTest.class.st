"
I test timestamps, durations and time zones.
"
Class {
	#name : 'CELTimeTest',
	#superclass : 'TestCase',
	#category : 'CEL-Tests-Evaluation',
	#package : 'CEL-Tests',
	#tag : 'Evaluation'
}

{ #category : 'private' }
CELTimeTest >> assert: aText gives: anObject [

	self assert: (CEL evaluate: aText) equals: anObject
]

{ #category : 'tests' }
CELTimeTest >> testFirstAndLastTimestampAsValues [

	| rule first last |
	rule := CELEnvironment new
		        variable: 't' type: DateAndTime;
		        compile: 'string(t)'.
	first := DateAndTime year: 1 month: 1 day: 1 hour: 0 minute: 0 second: 0 offset: Duration zero.
	last := DateAndTime year: 9999 month: 12 day: 31 hour: 23 minute: 59 second: 59 offset: Duration zero.
	self assert: (rule valueWith: { ('t' -> first) }) equals: '0001-01-01T00:00:00Z'.
	self assert: (rule valueWith: { ('t' -> last) }) equals: '9999-12-31T23:59:59Z'.
	self assert: (rule resultWith: { ('t' -> (first - 1 second)) }) kind equals: #overflow.
	self assert: (rule resultWith: { ('t' -> (last + 1 second)) }) kind equals: #overflow
]

{ #category : 'tests - time zones' }
CELTimeTest >> testNameOfATimeZoneCanChange [

	| name |
	name := 'Europe/Paris' copy.
	self assert: ((CELTimeZone named: name) offsetAt: 1719792000) equals: 7200.
	name replaceFrom: 1 to: 12 with: 'Asia/Kolkata'.
	self assert: ((CELTimeZone named: name) offsetAt: 1719792000) equals: 19800.
	self assert: ((CELTimeZone named: 'Europe/Paris') offsetAt: 1719792000) equals: 7200
]

{ #category : 'tests - time zones' }
CELTimeTest >> testNamesOfTimeZonesAreExact [
	"Some file systems find a file in small letters too. A rule gives the same answer on each of them."

	self assert: (CELTimeZone named: 'Europe/Paris') isNotNil.
	#( 'europe/paris' 'EUROPE/PARIS' 'Europe//Paris' 'Europe/Paris/' 'Europe/./Paris' ) do: [ :name |
		self assert: (CELTimeZone named: name) equals: nil ]
]

{ #category : 'tests - time zones' }
CELTimeTest >> testNamesOfTimeZonesAreNoPaths [

	#( '../../../etc/passwd' '/etc/passwd' 'Europe/../Europe/Paris' 'Europe' 'nowhere' 'Europe/Paris ' '+1' '25:00' ) do: [ :name |
		self assert: (CELTimeZone named: name) equals: nil ]
]

{ #category : 'tests - time zones' }
CELTimeTest >> testOldNamesOfTimeZones [
	"Each old name stands for a place that the operating system knows."

	CELTimeZone aliases associationsDo: [ :each |
			| zone |
			zone := CELTimeZone named: each value.
			self assert: zone isNotNil description: [ each value ].
			self assert: ((CELTimeZone named: each key) offsetAt: 1700000000) equals: (zone offsetAt: 1700000000) ]
]

{ #category : 'tests - durations' }
CELTimeTest >> testPrintDuration [

	self assert: 'string(duration("1h1m"))' gives: '3660s'.
	self assert: 'string(duration("-1500ms"))' gives: '-1.5s'
]

{ #category : 'tests - durations' }
CELTimeTest >> testReadDuration [

	#( '90s' 90000000000 '1h30m' 5400000000000 '1.5h' 5400000000000 '-2ms' -2000000 '1us' 1000 '0' 0 '.5s' 500000000 '3ns' 3 '+1s'
	   1000000000 ) pairsDo: [ :text :nanoseconds | self assert: (CELDurationFormat read: text) asNanoSeconds equals: nanoseconds ].
	#( '' '1' 's' '1d' '1 s' '1s ' '--1s' '1.s.' '1h-1m' ) do: [ :text | self assert: (CELDurationFormat read: text) equals: nil ].
	self assert: (CELDurationFormat read: '400000000000s') kind equals: #overflow
]

{ #category : 'tests - timestamps' }
CELTimeTest >> testReadTimestamp [

	self
		assert: (CELTimestampFormat read: '2024-02-29T12:00:00.5+02:00')
		equals: (DateAndTime fromString: '2024-02-29T10:00:00.5+00:00').
	#( '2023-02-29T12:00:00Z' '2024-02-29' '2024-02-29 12:00:00Z' '2024-02-29T12:00:00' '0000-01-01T00:00:00Z' '2024-02-29T24:00:00Z'
	   '2024-02-29T12:00:00Z ' 'x' ) do: [ :text | self assert: (CELTimestampFormat read: text) equals: nil ]
]

{ #category : 'tests - time zones' }
CELTimeTest >> testSummerTimeBegins [

	self assert: 'timestamp("2050-03-27T00:59:59Z").getHours("Europe/Paris")' gives: 1.
	self assert: 'timestamp("2050-03-27T01:00:00Z").getHours("Europe/Paris")' gives: 3
]

{ #category : 'tests - time zones' }
CELTimeTest >> testTimeZones [
	"These places changed their offsets often, or have none in full hours."

	#( 'Europe/Paris' '2024-07-01T12:00:00Z' 14 'Europe/Paris' '2024-01-01T12:00:00Z' 13 'Europe/Paris' '2050-07-01T12:00:00Z'
	   14 'Australia/Sydney' '2050-01-01T12:00:00Z' 23 'Asia/Kolkata' '2024-07-01T12:00:00Z' 17 'US/Central' '2024-07-01T12:00:00Z'
	   7 '-09:30' '2024-07-01T12:00:00Z' 2 'UTC' '2024-07-01T12:00:00Z' 12 ) groupsOf: 3 atATimeCollect: [ :each |
			self
				assert: ('timestamp("{1}").getHours("{2}")' format: {
							 each second.
							 each first })
				gives: each third ]
]

{ #category : 'tests - time zones' }
CELTimeTest >> testTimeZonesOfFolders [
	"The files are looked for once and read once, so a rule cannot make the image go to the disk again and again. The first folder that has a name wins."

	| before zone folder first second |
	before := CELTimeZone folders.
	zone := ((before collect: [ :each | each / 'Asia' / 'Kolkata' ]) detect: [ :each | each isFile ]) binaryReadStreamDo: [ :stream | stream upToEnd ].
	folder := FileSystem memory root.
	first := folder / 'first'.
	second := folder / 'second'.
	(first / 'Area') ensureCreateDirectory.
	(second / 'Area' / 'Part') ensureCreateDirectory.
	first / 'Area' / 'Here' binaryWriteStreamDo: [ :stream | stream nextPutAll: zone ].
	first / 'readme' writeStreamDo: [ :stream | stream << 'no time zone' ].
	second / 'Area' / 'Here' writeStreamDo: [ :stream | stream << 'no time zone' ].
	second / 'Area' / 'Part' / 'There' binaryWriteStreamDo: [ :stream | stream nextPutAll: zone ].
	second / 'Area' / 'Late' binaryWriteStreamDo: [ :stream | stream nextPutAll: zone ].
	[
		CELTimeZone folders: {
				first.
				(folder / 'missing').
				second }.
		self assert: ((CELTimeZone named: 'Area/Here') offsetAt: 1719792000) equals: 19800.
		self assert: ((CELTimeZone named: 'Area/Part/There') offsetAt: 1719792000) equals: 19800.
		#( 'Area' 'Area/Part' 'readme' 'Europe/Paris' ) do: [ :name | self assert: (CELTimeZone named: name) equals: nil ].
		folder ensureDeleteAllChildren.
		self assert: ((CELTimeZone named: 'Area/Here') offsetAt: 1719792000) equals: 19800.
		self assert: (CELTimeZone named: 'Area/Late') equals: nil ] ensure: [ CELTimeZone folders: before ]
]

{ #category : 'tests - timestamps' }
CELTimeTest >> testTimestampsHaveARange [

	#( 'timestamp("9999-12-31T23:59:59Z") + duration("1s")' 'timestamp("0001-01-01T00:00:00Z") - duration("1s")'
	   'timestamp(253402300800)' ) do: [ :text |
			| rule |
			rule := CELEnvironment new compile: text.
			self assert: (rule resultWith: #(  )) kind equals: #overflow ]
]
