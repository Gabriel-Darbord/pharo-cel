"
I am a place in a text as a person reads it: a line and a column, both counted from 1. A line ends at a line feed, a carriage return, or both together.

```smalltalk
(CELSourcePosition at: 7 in: 'a &&', String lf, 'b') line. ""2""
```
"
Class {
	#name : 'CELSourcePosition',
	#superclass : 'Object',
	#instVars : [
		'line',
		'column'
	],
	#category : 'CEL-Syntax',
	#package : 'CEL',
	#tag : 'Syntax'
}

{ #category : 'instance creation' }
CELSourcePosition class >> at: anInteger in: aString [

	^ self new setPosition: anInteger in: aString
]

{ #category : 'accessing' }
CELSourcePosition >> column [

	^ column
]

{ #category : 'testing' }
CELSourcePosition >> isLineEndAt: index in: aString [
	"A carriage return before a line feed is not the end yet."

	| character |
	character := aString at: index.
	character == Character lf ifTrue: [ ^ true ].
	^ character == Character cr and: [ (aString at: index + 1 ifAbsent: [ nil ]) ~~ Character lf ]
]

{ #category : 'accessing' }
CELSourcePosition >> line [

	^ line
]

{ #category : 'printing' }
CELSourcePosition >> printOn: aStream [

	aStream
		<< 'line ';
		print: line;
		<< ', column ';
		print: column
]

{ #category : 'initialization' }
CELSourcePosition >> setPosition: anInteger in: aString [

	| lineStart |
	line := 1.
	lineStart := 1.
	1 to: (anInteger - 1 min: aString size) do: [ :index |
			(self isLineEndAt: index in: aString) ifTrue: [
					line := line + 1.
					lineStart := index + 1 ] ].
	column := anInteger - lineStart + 1
]
