"
I match one of my parts, and I prefer the first ones: `a|b`.

```smalltalk
(CELRegexParser new parse: 'a|b') parts size ""2""
```
"
Class {
	#name : 'CELRegexAlternative',
	#superclass : 'CELRegexNode',
	#instVars : [
		'parts'
	],
	#category : 'CEL-Regex',
	#package : 'CEL',
	#tag : 'Regex'
}

{ #category : 'testing' }
CELRegexAlternative >> canBeEmpty [

	^ parts anySatisfy: [ :part | part canBeEmpty ]
]

{ #category : 'building' }
CELRegexAlternative >> instructionBefore: anInstruction in: aBuilder [

	| ways |
	ways := parts collect: [ :part | part instructionBefore: anInstruction in: aBuilder ].
	^ ways allButLast reverse inject: ways last into: [ :second :first | aBuilder branchTo: first or: second ]
]

{ #category : 'building' }
CELRegexAlternative >> instructionCount [
	"Not #sum:, for the same reason as in a CELRegexSequence."

	^ parts inject: parts size - 1 into: [ :count :part | count + part instructionCount ]
]

{ #category : 'testing' }
CELRegexAlternative >> isBeginOfText [

	^ parts allSatisfy: [ :part | part isBeginOfText ]
]

{ #category : 'accessing' }
CELRegexAlternative >> parts [

	^ parts
]

{ #category : 'accessing' }
CELRegexAlternative >> parts: anObject [

	parts := anObject
]
