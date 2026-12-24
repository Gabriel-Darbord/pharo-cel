"
I need a character of my set.

```smalltalk
(CELRegex on: 'a') start next accepts: $a codePoint ""true""
```
"
Class {
	#name : 'CELRegexCharacterInstruction',
	#superclass : 'CELRegexInstruction',
	#instVars : [
		'set',
		'next'
	],
	#category : 'CEL-Regex',
	#package : 'CEL',
	#tag : 'Regex'
}

{ #category : 'running' }
CELRegexCharacterInstruction >> accepts: aCodePoint [

	^ set includes: aCodePoint
]

{ #category : 'running' }
CELRegexCharacterInstruction >> addTo: threads marks: anArray [

	threads keep: self marks: anArray
]

{ #category : 'accessing' }
CELRegexCharacterInstruction >> next [

	^ next
]

{ #category : 'accessing' }
CELRegexCharacterInstruction >> next: anObject [

	next := anObject
]

{ #category : 'accessing' }
CELRegexCharacterInstruction >> set [

	^ set
]

{ #category : 'accessing' }
CELRegexCharacterInstruction >> set: anObject [

	set := anObject
]
