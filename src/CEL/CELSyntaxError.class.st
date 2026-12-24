"
I am signalled for a text that is not an expression. I know the line and the column where the text goes wrong, and what the parser expected there.

```smalltalk
[ CELParser parse: 'user.age >= ' ]
	on: CELSyntaxError
	do: [ :error | { error line. error column. error expected } ].
""{ 1. 13. 'an expression' }""
```

The first line and the first column are 1. A line ends at a line feed, a carriage return, or both together.
"
Class {
	#name : 'CELSyntaxError',
	#superclass : 'CELException',
	#instVars : [
		'source',
		'position',
		'problem',
		'expected'
	],
	#category : 'CEL-Errors',
	#package : 'CEL',
	#tag : 'Errors'
}

{ #category : 'signalling' }
CELSyntaxError class >> signalIn: aString at: anInteger problem: aProblem [

	^ self
		  signalIn: aString
		  at: anInteger
		  problem: aProblem
		  expected: nil
]

{ #category : 'signalling' }
CELSyntaxError class >> signalIn: aString at: anInteger problem: aProblem expected: anExpectation [

	^ self new
		  setSource: aString
		  position: anInteger
		  problem: aProblem
		  expected: anExpectation;
		  signal
]

{ #category : 'accessing' }
CELSyntaxError >> column [

	^ (CELSourcePosition at: position in: source) column
]

{ #category : 'accessing' }
CELSyntaxError >> expected [
	"What the parser expected at this place, or nil when no answer is better than the others."

	^ expected
]

{ #category : 'accessing' }
CELSyntaxError >> line [

	^ (CELSourcePosition at: position in: source) line
]

{ #category : 'accessing' }
CELSyntaxError >> messageText [

	^ String streamContents: [ :stream |
			  stream
				  << 'Line ';
				  print: self line;
				  << ', column ';
				  print: self column;
				  << ': ';
				  << problem ]
]

{ #category : 'accessing' }
CELSyntaxError >> position [
	"The place of the error in the text, counted from 1. It is one more than the size of the text when the text ends too early."

	^ position
]

{ #category : 'accessing' }
CELSyntaxError >> problem [
	"What is wrong, without the place."

	^ problem
]

{ #category : 'initialization' }
CELSyntaxError >> setSource: aString position: anInteger problem: aProblem expected: anExpectation [

	source := aString.
	position := anInteger.
	problem := aProblem.
	expected := anExpectation
]

{ #category : 'accessing' }
CELSyntaxError >> source [
	"The whole text that could not be read."

	^ source
]
