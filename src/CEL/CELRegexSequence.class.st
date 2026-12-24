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

{ #category : 'building' }
CELRegexSequence >> instructionBefore: anInstruction in: aBuilder [

	| next |
	next := anInstruction.
	parts reverseDo: [ :part | next := part instructionBefore: next in: aBuilder ].
	^ next
]

{ #category : 'building' }
CELRegexSequence >> instructionCount [

	^ parts sum: [ :part | part instructionCount ]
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
