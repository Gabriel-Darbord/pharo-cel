"
I remember the place in the text, which is the begin or the end of a group.

```smalltalk
(CELRegex on: 'a') start markIndex ""1""
```
"
Class {
	#name : 'CELRegexMarkInstruction',
	#superclass : 'CELRegexInstruction',
	#instVars : [
		'markIndex',
		'next'
	],
	#category : 'CEL-Regex',
	#package : 'CEL',
	#tag : 'Regex'
}

{ #category : 'running' }
CELRegexMarkInstruction >> addTo: threads marks: anArray [
	"Without an array nobody asks for the groups."

	threads add: next marks: (anArray ifNotNil: [
				 anArray copy
					 at: markIndex put: threads position;
					 yourself ])
]

{ #category : 'accessing' }
CELRegexMarkInstruction >> markIndex [

	^ markIndex
]

{ #category : 'accessing' }
CELRegexMarkInstruction >> markIndex: anObject [

	markIndex := anObject
]

{ #category : 'accessing' }
CELRegexMarkInstruction >> next [

	^ next
]

{ #category : 'accessing' }
CELRegexMarkInstruction >> next: anObject [

	next := anObject
]
