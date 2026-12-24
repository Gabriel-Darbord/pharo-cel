"
I am a match: a part of a text, with the parts that the groups of the pattern matched. The group 0 is the whole match. A group that took no part is nil.

```smalltalk
| match |
match := (CELRegex on: '(\w+)@(\w+)') firstMatchIn: 'me: ada@home'.
match text. ""'ada@home'""
match group: 1. ""'ada'""
match start ""5""
```
"
Class {
	#name : 'CELRegexMatch',
	#superclass : 'Object',
	#instVars : [
		'text',
		'marks'
	],
	#category : 'CEL-Regex',
	#package : 'CEL',
	#tag : 'Regex'
}

{ #category : 'instance creation' }
CELRegexMatch class >> text: aString marks: anArray [

	^ self new setText: aString marks: anArray
]

{ #category : 'accessing' }
CELRegexMatch >> end [
	"The index after my last character."

	^ marks second
]

{ #category : 'accessing' }
CELRegexMatch >> group: anInteger [

	^ (marks at: anInteger * 2 + 2) ifNotNil: [ :end | text copyFrom: (marks at: anInteger * 2 + 1) to: end - 1 ]
]

{ #category : 'testing' }
CELRegexMatch >> isEmpty [

	^ self start = self end
]

{ #category : 'printing' }
CELRegexMatch >> printOn: aStream [

	super printOn: aStream.
	aStream << '(' << self text << ')'
]

{ #category : 'initialization' }
CELRegexMatch >> setText: aString marks: anArray [

	text := aString.
	marks := anArray
]

{ #category : 'accessing' }
CELRegexMatch >> start [
	"The index of my first character."

	^ marks first
]

{ #category : 'accessing' }
CELRegexMatch >> text [

	^ self group: 0
]
