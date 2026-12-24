"
I make the instructions of a regular expression and give each one its number. A short pattern such as `(((a{100}){100}){100})` could need a million of them. So I count them first, and refuse to make more than my maximum.

```smalltalk
CELRegex on: '((a{100}){100}){100}' ""CELRegexError: The pattern is too large""
```
"
Class {
	#name : 'CELRegexBuilder',
	#superclass : 'Object',
	#instVars : [
		'size',
		'maximumSize',
		'hasAssertions'
	],
	#category : 'CEL-Regex',
	#package : 'CEL',
	#tag : 'Regex'
}

{ #category : 'accessing' }
CELRegexBuilder class >> sizeFor: aNode [
	"Answer what the size of my instance would be after #programFor:, without a maximum."

	^ aNode instructionCount + 3
]

{ #category : 'building' }
CELRegexBuilder >> add: anInstruction [

	size := size + 1.
	anInstruction index: size.
	^ anInstruction
]

{ #category : 'building' }
CELRegexBuilder >> addAssertion: anInstruction [

	hasAssertions := true.
	^ self add: anInstruction
]

{ #category : 'building' }
CELRegexBuilder >> branchTo: anInstruction or: anotherInstruction [

	^ self add: (CELRegexBranchInstruction new
			   first: anInstruction;
			   second: anotherInstruction;
			   yourself)
]

{ #category : 'accessing' }
CELRegexBuilder >> hasAssertions [

	^ hasAssertions
]

{ #category : 'initialization' }
CELRegexBuilder >> initialize [

	super initialize.
	size := 0.
	maximumSize := CELRegex maximumSize.
	hasAssertions := false
]

{ #category : 'building' }
CELRegexBuilder >> mark: anInteger before: anInstruction [

	^ self add: (CELRegexMarkInstruction new
			   markIndex: anInteger;
			   next: anInstruction;
			   yourself)
]

{ #category : 'accessing' }
CELRegexBuilder >> maximumSize [

	^ maximumSize
]

{ #category : 'building' }
CELRegexBuilder >> programFor: aNode [
	"Answer the first instruction. The marks 1 and 2 are for the whole match. A pattern that is too large is refused before anything is built."

	| end |
	(self class sizeFor: aNode) > maximumSize ifTrue: [ CELRegexError signal: 'The pattern is too large' ].
	end := self mark: 2 before: (self add: CELRegexEndInstruction new).
	^ self mark: 1 before: (aNode instructionBefore: end in: self)
]

{ #category : 'accessing' }
CELRegexBuilder >> size [

	^ size
]
