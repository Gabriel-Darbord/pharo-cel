"
I am the time zone of a place. I know when the difference to UTC changed, from the files of the operating system, and the rule for the time after the last change that is written there.

The files have the format TZif, RFC 9636. I read them only from the folders of `CELTimeZone class >> folders`, and only when the name is made of letters, digits, `_`, `+`, `-` and `/`.

```smalltalk
(CELTimeZone named: 'Europe/Paris') offsetAt: 1719792000 ""7200""
```
"
Class {
	#name : 'CELPlaceTimeZone',
	#superclass : 'CELTimeZone',
	#instVars : [
		'instants',
		'offsets',
		'firstOffset',
		'lastRule'
	],
	#category : 'CEL-Library',
	#package : 'CEL',
	#tag : 'Library'
}

{ #category : 'instance creation' }
CELPlaceTimeZone class >> fileNamed: aString in: aCollection [
	"Answer the first file of this name in the folders that has a time zone in it, or nil."

	aCollection do: [ :folder |
			| file |
			file := folder / aString.
			(file isFile and: [ (file binaryReadStreamDo: [ :stream | stream next: 4 ]) = 'TZif' asByteArray ]) ifTrue: [ ^ file ] ].
	^ nil
]

{ #category : 'instance creation' }
CELPlaceTimeZone class >> fromFile: aFile [

	^ self new setBytes: (aFile binaryReadStreamDo: [ :stream | stream next: (aFile size min: 1000000) ])
]

{ #category : 'accessing' }
CELPlaceTimeZone >> offsetAt: anInteger [

	| index |
	(instants isEmpty or: [ anInteger < instants first ]) ifTrue: [
			^ instants isEmpty & lastRule isNotNil
				  ifTrue: [ lastRule offsetAt: anInteger ]
				  ifFalse: [ firstOffset ] ].
	(anInteger >= instants last and: [ lastRule isNotNil ]) ifTrue: [ ^ lastRule offsetAt: anInteger ].
	index := instants findBinaryIndex: [ :instant | anInteger - instant ] do: [ :found | found ] ifNone: [ :before :after | before ].
	^ offsets at: index
]

{ #category : 'private' }
CELPlaceTimeZone >> readFrom: aStream size: anInteger [

	| counts kinds types |
	aStream skip: 20.
	counts := (1 to: 6) collect: [ :index | self readInteger: 4 from: aStream ].
	instants := (1 to: counts fourth) collect: [ :index | self readInteger: anInteger from: aStream ].
	kinds := aStream next: counts fourth.
	types := (1 to: counts fifth) collect: [ :index |
			         | offset |
			         offset := self readInteger: 4 from: aStream.
			         aStream skip: 2.
			         offset ].
	aStream skip: counts sixth + (counts third * (anInteger + 4)) + counts second + counts first.
	offsets := kinds asArray collect: [ :kind | types at: kind + 1 ].
	firstOffset := types first
]

{ #category : 'private' }
CELPlaceTimeZone >> readInteger: aSize from: aStream [

	| value |
	value := (aStream next: aSize) inject: 0 into: [ :sum :byte | sum * 256 + byte ].
	^ (value bitShift: 1 - (aSize * 8)) = 1
		  ifTrue: [ value - (1 bitShift: aSize * 8) ]
		  ifFalse: [ value ]
]

{ #category : 'private' }
CELPlaceTimeZone >> readRule: aString [

	aString ifEmpty: [ ^ nil ].
	^ CELDaylightTimeZone fromString: aString
]

{ #category : 'initialization' }
CELPlaceTimeZone >> setBytes: bytes [
	"The file has its data twice since version 2. The second time, points in time have 64 bits."

	| stream |
	stream := bytes readStream.
	(bytes at: 5) < 50
		ifTrue: [ self readFrom: stream size: 4 ]
		ifFalse: [
				self readFrom: stream size: 4.
				self readFrom: stream size: 8.
				stream next.
				lastRule := self readRule: (stream upTo: 10) asString ]
]
