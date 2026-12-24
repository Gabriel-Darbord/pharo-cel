"
I go on only if the place in the text is right.

```smalltalk
(CELRegex on: '^') start next class ""CELRegexAssertionInstruction""
```
"
Class {
	#name : 'CELRegexAssertionInstruction',
	#superclass : 'CELRegexInstruction',
	#instVars : [
		'condition',
		'next'
	],
	#category : 'CEL-Regex',
	#package : 'CEL',
	#tag : 'Regex'
}

{ #category : 'running' }
CELRegexAssertionInstruction >> addTo: threads marks: anArray [

	(condition value: threads previous value: threads next) ifTrue: [ threads add: next marks: anArray ]
]

{ #category : 'accessing' }
CELRegexAssertionInstruction >> condition [

	^ condition
]

{ #category : 'accessing' }
CELRegexAssertionInstruction >> condition: anObject [

	condition := anObject
]

{ #category : 'accessing' }
CELRegexAssertionInstruction >> next [

	^ next
]

{ #category : 'accessing' }
CELRegexAssertionInstruction >> next: anObject [

	next := anObject
]
