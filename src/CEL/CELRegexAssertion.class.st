"
I match no character, only a place between two of them, such as `^` or `\b`. My condition gets the code points on the two sides, or nil at an end of the text.

```smalltalk
(CELRegexParser new parse: '^') parts first class ""CELRegexAssertion""
```
"
Class {
	#name : 'CELRegexAssertion',
	#superclass : 'CELRegexNode',
	#instVars : [
		'condition',
		'isBeginOfText'
	],
	#category : 'CEL-Regex',
	#package : 'CEL',
	#tag : 'Regex'
}

{ #category : 'instance creation' }
CELRegexAssertion class >> beginOfLine [

	^ self on: [ :previous :next | previous isNil or: [ previous = 10 ] ]
]

{ #category : 'instance creation' }
CELRegexAssertion class >> beginOfText [

	^ (self on: [ :previous :next | previous isNil ])
		  isBeginOfText: true;
		  yourself
]

{ #category : 'instance creation' }
CELRegexAssertion class >> endOfLine [

	^ self on: [ :previous :next | next isNil or: [ next = 10 ] ]
]

{ #category : 'instance creation' }
CELRegexAssertion class >> endOfText [

	^ self on: [ :previous :next | next isNil ]
]

{ #category : 'testing' }
CELRegexAssertion class >> isWord: aCodePoint [
	"The same characters as `\w`. A pattern can ask thousands of times for each character, so I do not look for the set."

	aCodePoint ifNil: [ ^ false ].
	^ (aCodePoint between: 97 and: 122) or: [
		  (aCodePoint between: 65 and: 90) or: [ (aCodePoint between: 48 and: 57) or: [ aCodePoint = 95 ] ] ]
]

{ #category : 'instance creation' }
CELRegexAssertion class >> noWordBoundary [

	^ self on: [ :previous :next | (self isWord: previous) = (self isWord: next) ]
]

{ #category : 'instance creation' }
CELRegexAssertion class >> on: aBlock [

	^ self new
		  condition: aBlock;
		  isBeginOfText: false;
		  yourself
]

{ #category : 'instance creation' }
CELRegexAssertion class >> wordBoundary [

	^ self on: [ :previous :next | (self isWord: previous) ~= (self isWord: next) ]
]

{ #category : 'testing' }
CELRegexAssertion >> canBeEmpty [

	^ true
]

{ #category : 'accessing' }
CELRegexAssertion >> condition [

	^ condition
]

{ #category : 'accessing' }
CELRegexAssertion >> condition: anObject [

	condition := anObject
]

{ #category : 'building' }
CELRegexAssertion >> instructionBefore: anInstruction in: aBuilder [

	^ aBuilder addAssertion: (CELRegexAssertionInstruction new
			   condition: condition;
			   next: anInstruction;
			   yourself)
]

{ #category : 'building' }
CELRegexAssertion >> instructionCount [

	^ 1
]

{ #category : 'testing' }
CELRegexAssertion >> isBeginOfText [

	^ isBeginOfText
]

{ #category : 'accessing' }
CELRegexAssertion >> isBeginOfText: anObject [

	isBeginOfText := anObject
]
