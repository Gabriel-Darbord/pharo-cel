"
I collect the instructions that are possible at one place of a text, the preferred ones first. An instruction that is already in me is not added again, and this is what makes the time linear.

```smalltalk
((CELRegex on: '(a)(b)?') firstMatchIn: 'cab') class ""CELRegexMatch""
```
"
Class {
	#name : 'CELRegexThreads',
	#superclass : 'Object',
	#instVars : [
		'instructions',
		'marks',
		'visited',
		'previous',
		'next',
		'position'
	],
	#category : 'CEL-Regex',
	#package : 'CEL',
	#tag : 'Regex'
}

{ #category : 'instance creation' }
CELRegexThreads class >> size: anInteger previous: aCodePoint next: anotherCodePoint position: aPosition [
	"The size is the number of instructions of the program."

	^ self new
		  setSize: anInteger
		  previous: aCodePoint
		  next: anotherCodePoint
		  position: aPosition
]

{ #category : 'adding' }
CELRegexThreads >> add: anInstruction marks: anArray [

	(visited at: anInstruction index) = 0 ifFalse: [ ^ self ].
	visited at: anInstruction index put: 1.
	anInstruction addTo: self marks: anArray
]

{ #category : 'enumerating' }
CELRegexThreads >> do: aBlock [

	instructions with: marks do: aBlock
]

{ #category : 'accessing' }
CELRegexThreads >> instructions [

	^ instructions
]

{ #category : 'adding' }
CELRegexThreads >> keep: anInstruction marks: anArray [

	instructions add: anInstruction.
	marks add: anArray
]

{ #category : 'accessing' }
CELRegexThreads >> next [
	"The code point after this place, or nil."

	^ next
]

{ #category : 'accessing' }
CELRegexThreads >> position [

	^ position
]

{ #category : 'accessing' }
CELRegexThreads >> previous [
	"The code point before this place, or nil."

	^ previous
]

{ #category : 'initialization' }
CELRegexThreads >> setSize: anInteger previous: aCodePoint next: anotherCodePoint position: aPosition [

	visited := ByteArray new: anInteger.
	instructions := OrderedCollection new.
	marks := OrderedCollection new.
	previous := aCodePoint.
	next := anotherCodePoint.
	position := aPosition
]
