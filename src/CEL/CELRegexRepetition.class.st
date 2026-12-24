"
I match my part several times: `a*`, `a+?`, `a{2,5}`. My maximum is nil if there is none. I prefer many times, unless I am not greedy.

```smalltalk
(CELRegexParser new parse: 'a+') parts first minimum ""1""
```
"
Class {
	#name : 'CELRegexRepetition',
	#superclass : 'CELRegexNode',
	#instVars : [
		'part',
		'minimum',
		'maximum',
		'isGreedy'
	],
	#category : 'CEL-Regex',
	#package : 'CEL',
	#tag : 'Regex'
}

{ #category : 'building' }
CELRegexRepetition >> branch: aBranch into: anInstruction orSkipTo: anotherInstruction [

	isGreedy
		ifTrue: [
				aBranch
					first: anInstruction;
					second: anotherInstruction ]
		ifFalse: [
				aBranch
					first: anotherInstruction;
					second: anInstruction ]
]

{ #category : 'testing' }
CELRegexRepetition >> canBeEmpty [

	^ minimum = 0 or: [ part canBeEmpty ]
]

{ #category : 'testing' }
CELRegexRepetition >> hasInstructions [

	^ maximum ~= 0 and: [ part hasInstructions ]
]

{ #category : 'building' }
CELRegexRepetition >> instructionBefore: anInstruction in: aBuilder [
	"A part such as `a{2,4}` is built as `aa(a(a)?)?`."

	^ maximum
		  ifNil: [ self repeat: minimum - 1 before: (self loopBefore: anInstruction in: aBuilder) in: aBuilder ]
		  ifNotNil: [ self repeat: minimum before: (self optionsBefore: anInstruction in: aBuilder) in: aBuilder ]
]

{ #category : 'building' }
CELRegexRepetition >> instructionCount [

	| count |
	count := part instructionCount.
	maximum ifNotNil: [ ^ minimum * count + (maximum - minimum * (count + 1)) ].
	^ (minimum max: 1) * count + self loopCount
]

{ #category : 'testing' }
CELRegexRepetition >> isBeginOfText [

	^ minimum > 0 and: [ part isBeginOfText ]
]

{ #category : 'accessing' }
CELRegexRepetition >> isGreedy [

	^ isGreedy
]

{ #category : 'accessing' }
CELRegexRepetition >> isGreedy: anObject [

	isGreedy := anObject
]

{ #category : 'building' }
CELRegexRepetition >> loopBefore: anInstruction in: aBuilder [
	"The branch comes after the part, so that the part runs once at least. For `*` another branch before it can leave out everything. This is also right for a part that can be empty."

	| branch begin |
	branch := aBuilder branchTo: nil or: nil.
	begin := part instructionBefore: branch in: aBuilder.
	self branch: branch into: begin orSkipTo: anInstruction.
	minimum > 0 ifTrue: [ ^ begin ].
	part canBeEmpty ifFalse: [ ^ branch ].
	^ self optionOf: begin before: anInstruction in: aBuilder
]

{ #category : 'building' }
CELRegexRepetition >> loopCount [
	"Answer how many branches #loopBefore:in: makes."

	^ (minimum = 0 and: [ part canBeEmpty ])
		  ifTrue: [ 2 ]
		  ifFalse: [ 1 ]
]

{ #category : 'accessing' }
CELRegexRepetition >> maximum [

	^ maximum
]

{ #category : 'accessing' }
CELRegexRepetition >> maximum: anObject [

	maximum := anObject
]

{ #category : 'accessing' }
CELRegexRepetition >> minimum [

	^ minimum
]

{ #category : 'accessing' }
CELRegexRepetition >> minimum: anObject [

	minimum := anObject
]

{ #category : 'building' }
CELRegexRepetition >> optionOf: anInstruction before: anotherInstruction in: aBuilder [

	| branch |
	branch := aBuilder branchTo: nil or: nil.
	self branch: branch into: anInstruction orSkipTo: anotherInstruction.
	^ branch
]

{ #category : 'building' }
CELRegexRepetition >> optionsBefore: anInstruction in: aBuilder [

	| next |
	next := anInstruction.
	maximum - minimum timesRepeat: [
		next := self optionOf: (part instructionBefore: next in: aBuilder) before: anInstruction in: aBuilder ].
	^ next
]

{ #category : 'accessing' }
CELRegexRepetition >> part [

	^ part
]

{ #category : 'accessing' }
CELRegexRepetition >> part: anObject [

	part := anObject
]

{ #category : 'building' }
CELRegexRepetition >> repeat: anInteger before: anInstruction in: aBuilder [

	| next |
	next := anInstruction.
	anInteger timesRepeat: [ next := part instructionBefore: next in: aBuilder ].
	^ next
]

{ #category : 'accessing' }
CELRegexRepetition >> simplest [

	^ (minimum = 1 and: [ maximum = 1 ])
		  ifTrue: [ part simplest ]
		  ifFalse: [ self ]
]
