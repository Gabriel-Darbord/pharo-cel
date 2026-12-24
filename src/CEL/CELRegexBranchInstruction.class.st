"
I go on in two ways, and prefer the first one.

```smalltalk
(CELRegex on: 'a|b') start next class ""CELRegexBranchInstruction""
```
"
Class {
	#name : 'CELRegexBranchInstruction',
	#superclass : 'CELRegexInstruction',
	#instVars : [
		'first',
		'second'
	],
	#category : 'CEL-Regex',
	#package : 'CEL',
	#tag : 'Regex'
}

{ #category : 'running' }
CELRegexBranchInstruction >> addTo: threads marks: anArray [

	threads add: first marks: anArray.
	threads add: second marks: anArray
]

{ #category : 'accessing' }
CELRegexBranchInstruction >> first [

	^ first
]

{ #category : 'accessing' }
CELRegexBranchInstruction >> first: anObject [

	first := anObject
]

{ #category : 'accessing' }
CELRegexBranchInstruction >> second [

	^ second
]

{ #category : 'accessing' }
CELRegexBranchInstruction >> second: anObject [

	second := anObject
]
