"
I am signaled when a text cannot become a rule, because of its syntax or of its types. I know what is wrong and where.

```smalltalk
[ CELEnvironment new compile: '1 +' ]
	on: CELCompilationError
	do: [ :error | error line -> error column ]. ""1->4""
```
"
Class {
	#name : 'CELCompilationError',
	#superclass : 'CELException',
	#instVars : [
		'source',
		'position',
		'problem'
	],
	#category : 'CEL-Errors',
	#package : 'CEL',
	#tag : 'Errors'
}

{ #category : 'signaling' }
CELCompilationError class >> signalIn: aString at: anInteger problem: aProblem [

	^ self new
		  setSource: aString position: anInteger problem: aProblem;
		  signal
]

{ #category : 'accessing' }
CELCompilationError >> column [

	^ (CELSourcePosition at: position in: source) column
]

{ #category : 'accessing' }
CELCompilationError >> line [

	^ (CELSourcePosition at: position in: source) line
]

{ #category : 'accessing' }
CELCompilationError >> messageText [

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
CELCompilationError >> position [
	"The place of the error in the text, counted from 1. It is one more than the size of the text when the text ends too early."

	^ position
]

{ #category : 'accessing' }
CELCompilationError >> problem [
	"What is wrong, without the place."

	^ problem
]

{ #category : 'initialization' }
CELCompilationError >> setSource: aString position: anInteger problem: aProblem [

	source := aString.
	position := anInteger.
	problem := aProblem
]

{ #category : 'accessing' }
CELCompilationError >> source [
	"The whole text that could not become a rule."

	^ source
]
