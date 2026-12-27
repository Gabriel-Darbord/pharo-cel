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
		'aliases',
		'session'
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
	session := nil
]

{ #category : 'instance creation' }
CELTimeZone class >> named: aString [
	"Answer nil if there is no such time zone."

	| offset |
	(#( '' 'UTC' ) includes: aString) ifTrue: [ ^ CELFixedTimeZone offset: 0 ].
	offset := self readOffset: aString.
	offset ifNotNil: [ ^ CELFixedTimeZone offset: offset ].
	^ self places at: aString ifPresent: [ :file | file zone ] ifAbsent: [ nil ]
]

{ #category : 'private' }
CELTimeZone class >> places [
	"Answer a CELTimeZoneFile for each name. All names are read at once, so a rule never waits for the disk to look for a name that does not exist, and it cannot fill the memory with names. An image can start again on another machine, so the names are read again then."

	session == Smalltalk session ifFalse: [
			places := self readPlaces.
			session := Smalltalk session ].
	^ places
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

{ #category : 'private' }
CELTimeZone class >> readPlaces [
	"The first folder that has a name wins."

	| result |
	result := Dictionary new.
	self folders do: [ :folder | self readPlacesIn: folder prefix: '' into: result ].
	self aliases keysAndValuesDo: [ :oldName :newName |
		result at: newName ifPresent: [ :file | result at: oldName ifAbsentPut: [ file ] ] ].
	^ result
]

{ #category : 'private' }
CELTimeZone class >> readPlacesIn: aFolder prefix: aString into: aDictionary [
	"No name has more than four parts, such as `posix/America/Indiana/Knox`. A link to a folder around it would go on forever."

	| entries |
	(aString occurrencesOf: $/) > 3 ifTrue: [ ^ self ].
	entries := [ aFolder entries ]
		           on: FileException , DirectoryDoesNotExist
		           do: [ ^ self ].
	entries do: [ :entry |
			| place |
			place := aString , entry basename.
			entry isDirectory
				ifTrue: [ self readPlacesIn: entry reference prefix: place , '/' into: aDictionary ]
				ifFalse: [ aDictionary at: place ifAbsentPut: [ CELTimeZoneFile on: entry reference ] ] ]
]

{ #category : 'class initialization' }
CELTimeZone class >> reset [
	"See CEL class>>#reset. The folders stay, because the program can have chosen them."

	aliases := nil.
	places := nil.
	session := nil
]

{ #category : 'accessing' }
CELTimeZone >> offsetAt: anInteger [
	"Answer how many seconds the time of the place is before UTC. The argument is in seconds since 1970, in UTC."

	^ self subclassResponsibility
]
