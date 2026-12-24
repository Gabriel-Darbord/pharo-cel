"
I am a time zone with the same difference to UTC all the time.

```smalltalk
(CELFixedTimeZone offset: 3600) offsetAt: 1719792000 ""3600""
```
"
Class {
	#name : 'CELFixedTimeZone',
	#superclass : 'CELTimeZone',
	#instVars : [
		'offset'
	],
	#category : 'CEL-Library',
	#package : 'CEL',
	#tag : 'Library'
}

{ #category : 'instance creation' }
CELFixedTimeZone class >> offset: anInteger [

	^ self new setOffset: anInteger
]

{ #category : 'accessing' }
CELFixedTimeZone >> offsetAt: anInteger [

	^ offset
]

{ #category : 'initialization' }
CELFixedTimeZone >> setOffset: anInteger [

	offset := anInteger
]
