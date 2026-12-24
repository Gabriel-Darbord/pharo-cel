"
I am a file that can have a time zone in it. I read it when somebody asks for the zone for the first time, and only once.

```smalltalk
(CELTimeZoneFile on: '/usr/share/zoneinfo/Europe/Paris' asFileReference) zone ""a CELPlaceTimeZone""
```
"
Class {
	#name : 'CELTimeZoneFile',
	#superclass : 'Object',
	#instVars : [
		'file',
		'zone',
		'wasRead'
	],
	#category : 'CEL-Library',
	#package : 'CEL',
	#tag : 'Library'
}

{ #category : 'instance creation' }
CELTimeZoneFile class >> on: aFileReference [

	^ self new setFile: aFileReference
]

{ #category : 'initialization' }
CELTimeZoneFile >> initialize [

	super initialize.
	wasRead := false
]

{ #category : 'initialization' }
CELTimeZoneFile >> setFile: aFileReference [

	file := aFileReference
]

{ #category : 'accessing' }
CELTimeZoneFile >> zone [
	"Answer nil if the file has something else in it, or if it cannot be read. A rule must not learn the path of the file from an error."

	wasRead ifFalse: [
			zone := [ CELPlaceTimeZone fromFile: file ]
				        on: FileException
				        do: [ nil ].
			wasRead := true ].
	^ zone
]
