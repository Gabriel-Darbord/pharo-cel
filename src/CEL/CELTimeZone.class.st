"
I give the difference in seconds between the time of a place and UTC. My name is `UTC`, a fixed difference such as `+02:00`, or the name of a place such as `Europe/Paris`.

```smalltalk
(CELTimeZone named: '-08:00') offsetAt: 1719792000. ""-28800""
CELTimeZone named: 'Mars/Olympus' ""nil""
```
"
Class {
	#name : 'CELTimeZone',
	#superclass : 'Object',
	#classInstVars : [
		'folders',
		'places',
		'aliases'
	],
	#category : 'CEL-Library',
	#package : 'CEL',
	#tag : 'Library'
}

{ #category : 'accessing' }
CELTimeZone class >> aliases [
	"Old names of time zones that many systems do not install any more, from the file `backward` of the IANA database."

	^ aliases ifNil: [
			  aliases := Dictionary newFromPairs:
				             #( 'US/Alaska' 'America/Anchorage' 'US/Arizona' 'America/Phoenix' 'US/Central' 'America/Chicago'
				                'US/Eastern' 'America/New_York' 'US/Hawaii' 'Pacific/Honolulu' 'US/Michigan' 'America/Detroit'
				                'US/Mountain' 'America/Denver' 'US/Pacific' 'America/Los_Angeles' 'Canada/Atlantic' 'America/Halifax'
				                'Canada/Central' 'America/Winnipeg' 'Canada/Eastern' 'America/Toronto' 'Canada/Mountain' 'America/Edmonton'
				                'Canada/Newfoundland' 'America/St_Johns' 'Canada/Pacific' 'America/Vancouver' 'Brazil/East' 'America/Sao_Paulo'
				                'America/Buenos_Aires' 'America/Argentina/Buenos_Aires' 'America/Indianapolis' 'America/Indiana/Indianapolis'
				                'Asia/Calcutta' 'Asia/Kolkata' 'Asia/Katmandu' 'Asia/Kathmandu' 'Asia/Rangoon' 'Asia/Yangon' 'Asia/Saigon'
				                'Asia/Ho_Chi_Minh' 'Europe/Kiev' 'Europe/Kyiv' 'GB' 'Europe/London' 'Eire' 'Europe/Dublin' 'Egypt' 'Africa/Cairo'
				                'Hongkong' 'Asia/Hong_Kong' 'Israel' 'Asia/Jerusalem' 'Japan' 'Asia/Tokyo' 'NZ' 'Pacific/Auckland'
				                'PRC' 'Asia/Shanghai' 'ROK' 'Asia/Seoul' 'Singapore' 'Asia/Singapore' 'Turkey' 'Europe/Istanbul'
				                'Zulu' 'Etc/UTC' ) ]
]

{ #category : 'private' }
CELTimeZone class >> fileNamed: aString [
	"Answer nil if there is no such place."

	^ (CELPlaceTimeZone fileNamed: aString in: self folders) ifNil: [
		  self aliases at: aString ifPresent: [ :newName | CELPlaceTimeZone fileNamed: newName in: self folders ] ifAbsent: [ nil ] ]
]

{ #category : 'accessing' }
CELTimeZone class >> folders [
	"The folders where an operating system can have its time zones. Windows has none: put the folder of a copy of the IANA database here."

	^ folders ifNil: [
			  folders := #( '/usr/share/zoneinfo' '/usr/lib/zoneinfo' '/usr/share/lib/zoneinfo' '/etc/zoneinfo' ) collect: [ :path |
				             path asFileReference ] ]
]

{ #category : 'accessing' }
CELTimeZone class >> folders: aCollection [

	folders := aCollection.
	places := nil
]

{ #category : 'testing' }
CELTimeZone class >> isPlaceName: aString [
	"The name becomes a part of the path of a file, so it can have no dot in it, and no empty part."

	^ (aString size between: 1 and: 64) and: [
			  (aString allSatisfy: [ :each | each asciiValue < 128 and: [ each isAlphaNumeric or: [ '_+-/' includes: each ] ] ]) and: [
				  ($/ split: aString) noneSatisfy: [ :part | part isEmpty ] ] ]
]

{ #category : 'instance creation' }
CELTimeZone class >> named: aString [
	"Answer nil if there is no such time zone."

	| offset |
	(#( '' 'UTC' ) includes: aString) ifTrue: [ ^ CELFixedTimeZone offset: 0 ].
	offset := self readOffset: aString.
	offset ifNotNil: [ ^ CELFixedTimeZone offset: offset ].
	^ (self isPlaceName: aString) ifTrue: [ self placeNamed: aString ]
]

{ #category : 'private' }
CELTimeZone class >> placeNamed: aString [
	"Some file systems find `europe/PARIS` too. I keep only one spelling of each name, the last one, so that a rule cannot fill the memory with thousands of them. A zone is read once."

	| known file zone |
	places ifNil: [ places := Dictionary new ].
	known := places at: aString asLowercase ifAbsent: [ nil ].
	(known isNotNil and: [ known key = aString ]) ifTrue: [ ^ known value ].
	file := (self fileNamed: aString) ifNil: [ ^ nil ].
	zone := known ifNil: [ CELPlaceTimeZone fromFile: file ] ifNotNil: [ known value ].
	places at: aString asLowercase put: aString copy -> zone.
	^ zone
]

{ #category : 'private' }
CELTimeZone class >> readOffset: aString [
	"Answer the seconds in a text such as `+02:00` or `02:00`, or nil."

	| text parts offset |
	text := ('+-' includes: aString first)
		        ifTrue: [ aString allButFirst ]
		        ifFalse: [ aString ].
	parts := $: split: text.
	(parts size = 2 and: [
		 parts allSatisfy: [ :part | (part size between: 1 and: 2) and: [ part allSatisfy: [ :each | each between: $0 and: $9 ] ] ] ])
		ifFalse: [ ^ nil ].
	(parts first asInteger > 23 or: [ parts second asInteger > 59 ]) ifTrue: [ ^ nil ].
	offset := parts first asInteger * 60 + parts second asInteger * 60.
	^ aString first = $-
		  ifTrue: [ offset negated ]
		  ifFalse: [ offset ]
]

{ #category : 'accessing' }
CELTimeZone >> offsetAt: anInteger [
	"Answer how many seconds the time of the place is before UTC. The argument is in seconds since 1970, in UTC."

	^ self subclassResponsibility
]
