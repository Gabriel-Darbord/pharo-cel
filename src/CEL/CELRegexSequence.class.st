"
I match my parts one after the other. Without parts I match the empty text.

```smalltalk
(CELRegexParser new parse: 'ab') parts size ""2""
```
"
Class {
	#name : 'CELRegexSequence',
	#superclass : 'CELRegexNode',
	#instVars : [
		'parts'
	],
	#category : 'CEL-Regex',
	#package : 'CEL',
	#tag : 'Regex'
}

{ #category : 'testing' }
CELRegexSequence >> canBeEmpty [

	^ parts allSatisfy: [ :part | part canBeEmpty ]
]

{ #category : 'testing' }
CELRegexSequence >> hasInstructions [

	^ parts isNotEmpty
]

{ #category : 'building' }
CELRegexSequence >> instructionBefore: anInstruction in: aBuilder [

	| next |
	next := anInstruction.
	parts reverseDo: [ :part | next := part instructionBefore: next in: aBuilder ].
	^ next
]

{ #category : 'building' }
CELRegexSequence >> instructionCount [
	"Not #sum:, which asks the first part twice. In groups in each other the time would double with each group."

	^ parts inject: 0 into: [ :count :part | count + part instructionCount ]
]

{ #category : 'testing' }
CELRegexSequence >> isBeginOfText [

	^ parts isNotEmpty and: [ parts first isBeginOfText ]
]

{ #category : 'accessing' }
CELRegexSequence >> parts [

	^ parts
]

{ #category : 'accessing' }
CELRegexSequence >> parts: anObject [

	parts := anObject
]

{ #category : 'accessing' }
CELRegexSequence >> simplest [

	^ parts size = 1
		  ifTrue: [ parts first ]
		  ifFalse: [ self ]
]
