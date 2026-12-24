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
	#superclass : 'CELCompilationError',
	#instVars : [
		'expected'
	],
	#category : 'CEL-Errors',
	#package : 'CEL',
	#tag : 'Errors'
}

{ #category : 'signaling' }
CELSyntaxError class >> signalIn: aString at: anInteger problem: aProblem [

	^ self signalIn: aString at: anInteger problem: aProblem expected: nil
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
CELSyntaxError >> expected [
	"What the parser expected at this place, or nil when no answer is better than the others."

	^ expected
]

{ #category : 'initialization' }
CELSyntaxError >> setSource: aString position: anInteger problem: aProblem expected: anExpectation [

	self setSource: aString position: anInteger problem: aProblem.
	expected := anExpectation
]
