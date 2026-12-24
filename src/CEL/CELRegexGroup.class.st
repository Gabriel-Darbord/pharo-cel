"
I match what my part matches, and remember where it was. I am `(a)` in a pattern.

```smalltalk
(CELRegexParser new parse: '(a)') parts first number ""1""
```
"
Class {
	#name : 'CELRegexGroup',
	#superclass : 'CELRegexNode',
	#instVars : [
		'part',
		'number'
	],
	#category : 'CEL-Regex',
	#package : 'CEL',
	#tag : 'Regex'
}

{ #category : 'testing' }
CELRegexGroup >> canBeEmpty [

	^ part canBeEmpty
]

{ #category : 'building' }
CELRegexGroup >> instructionBefore: anInstruction in: aBuilder [

	| end |
	end := aBuilder mark: number * 2 + 2 before: anInstruction.
	^ aBuilder mark: number * 2 + 1 before: (part instructionBefore: end in: aBuilder)
]

{ #category : 'building' }
CELRegexGroup >> instructionCount [

	^ part instructionCount + 2
]

{ #category : 'testing' }
CELRegexGroup >> isBeginOfText [

	^ part isBeginOfText
]

{ #category : 'accessing' }
CELRegexGroup >> number [

	^ number
]

{ #category : 'accessing' }
CELRegexGroup >> number: anObject [

	number := anObject
]

{ #category : 'accessing' }
CELRegexGroup >> part [

	^ part
]

{ #category : 'accessing' }
CELRegexGroup >> part: anObject [

	part := anObject
]
