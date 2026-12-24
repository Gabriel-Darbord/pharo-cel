"
I am the end of the pattern: who comes to me has found a match.

```smalltalk
(CELRegex on: 'a') start next next next isEnd ""true""
```
"
Class {
	#name : 'CELRegexEndInstruction',
	#superclass : 'CELRegexInstruction',
	#category : 'CEL-Regex',
	#package : 'CEL',
	#tag : 'Regex'
}

{ #category : 'running' }
CELRegexEndInstruction >> addTo: threads marks: anArray [

	threads keep: self marks: anArray
]

{ #category : 'testing' }
CELRegexEndInstruction >> isEnd [

	^ true
]
