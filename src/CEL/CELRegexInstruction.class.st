"
I am an instruction of a regular expression that is ready to run. I know what follows me, so all of us together are the program. My index is my number in it.

```smalltalk
(CELRegex on: 'a') start next class ""CELRegexCharacterInstruction""
```
"
Class {
	#name : 'CELRegexInstruction',
	#superclass : 'Object',
	#instVars : [
		'index'
	],
	#category : 'CEL-Regex',
	#package : 'CEL',
	#tag : 'Regex'
}

{ #category : 'running' }
CELRegexInstruction >> accepts: aCodePoint [

	^ false
]

{ #category : 'running' }
CELRegexInstruction >> addTo: threads marks: anArray [
	"Add me to the threads, or what comes after me if I need no character."

	self subclassResponsibility
]

{ #category : 'accessing' }
CELRegexInstruction >> index [

	^ index
]

{ #category : 'accessing' }
CELRegexInstruction >> index: anObject [

	index := anObject
]

{ #category : 'testing' }
CELRegexInstruction >> isEnd [

	^ false
]
