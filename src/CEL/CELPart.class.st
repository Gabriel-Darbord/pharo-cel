"
I am a part of a rule that ran, with what it gave. My parts are those that explain it. See CELExplanation.

```smalltalk
((CELEnvironment new compile: '1 + 1 > 3') explainWith: {  }) part parts first resultText ""'2'""
```
"
Class {
	#name : 'CELPart',
	#superclass : 'Object',
	#instVars : [
		'node',
		'result',
		'parts',
		'omittedCount',
		'resultText',
		'origin'
	],
	#category : 'CEL-Explanation',
	#package : 'CEL',
	#tag : 'Explanation'
}

{ #category : 'accessing' }
CELPart class >> maximumParts [
	"How many parts I keep. Of a loop, the first ones and the last one are enough to see what it does."

	^ 10
]

{ #category : 'instance creation' }
CELPart class >> on: aNode [

	^ self new setNode: aNode
]

{ #category : 'adding' }
CELPart >> add: aPart [

	parts size < self class maximumParts ifFalse: [
			parts removeLast.
			omittedCount := omittedCount + 1 ].
	parts addLast: aPart
]

{ #category : 'writing' }
CELPart >> describeIn: anEnvironment [
	"Write the results now, because the objects of the program can change later."

	resultText := CELDescriber textOf: result in: anEnvironment.
	(self isDefaultIn: anEnvironment) ifTrue: [ resultText := resultText , ' (not set)' ].
	parts do: [ :part | part describeIn: anEnvironment ]
]

{ #category : 'adding' }
CELPart >> finishWith: aValue [
	"I ran to my end. Forget the parts that do not explain the result."

	result := aValue.
	CELPartChooser new choosePartsOf: self
]

{ #category : 'testing' }
CELPart >> isDefaultIn: anEnvironment [
	"Whether I read a field of a message that is not set. Its default looks like a value that somebody gave."

	(origin isNil or: [ origin celType isMessageWithFields not ]) ifTrue: [ ^ false ].
	^ ([ origin celHasFieldAt: node field in: (CELDescriber runIn: anEnvironment) ]
		   on: CELInterruption
		   do: [ :interruption | interruption result ]) == false
]

{ #category : 'adding' }
CELPart >> keepParts: aCollection [

	parts := aCollection asOrderedCollection.
	omittedCount := 0
]

{ #category : 'accessing' }
CELPart >> node [

	^ node
]

{ #category : 'accessing' }
CELPart >> omittedCount [
	"How many parts are left out before the last one."

	^ omittedCount
]

{ #category : 'accessing' }
CELPart >> origin: aValue [
	"The value whose field I read."

	origin := aValue
]

{ #category : 'accessing' }
CELPart >> parts [
	"The parts of me that explain my result."

	^ parts
]

{ #category : 'printing' }
CELPart >> printOn: aStream [

	super printOn: aStream.
	aStream << '(' << self source << ')'
]

{ #category : 'accessing' }
CELPart >> result [
	"What I gave, as rules see it: a value, a CELFailure or a CELUnknown."

	^ result
]

{ #category : 'accessing' }
CELPart >> resultText [

	^ resultText
]

{ #category : 'initialization' }
CELPart >> setNode: aNode [

	node := aNode.
	parts := OrderedCollection new.
	omittedCount := 0
]

{ #category : 'accessing' }
CELPart >> source [

	^ node printString
]

{ #category : 'private' }
CELPart >> writeLine: aString on: aStream level: anInteger [

	anInteger timesRepeat: [ aStream << '  ' ].
	aStream
		<< aString;
		lf
]

{ #category : 'writing' }
CELPart >> writeOn: aStream level: anInteger [

	self writeLine: (self source contractTo: 100) , ': ' , resultText on: aStream level: anInteger.
	parts withIndexDo: [ :part :index |
			(index = parts size and: [ omittedCount > 0 ]) ifTrue: [
				self writeLine: '... ' , omittedCount printString , ' more' on: aStream level: anInteger + 1 ].
			part writeOn: aStream level: anInteger + 1 ]
]
