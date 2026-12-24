"
I am one state of a text that is being matched: the instructions that are possible now. For each ASCII character I remember which one of us comes next.

```smalltalk
(CELRegex on: '(a+)+b') matches: (String new: 1000 withAll: $a) ""false""
```
"
Class {
	#name : 'CELRegexStateSet',
	#superclass : 'Object',
	#instVars : [
		'regex',
		'instructions',
		'previous',
		'transitions',
		'isFinal',
		'isAccepting'
	],
	#category : 'CEL-Regex',
	#package : 'CEL',
	#tag : 'Regex'
}

{ #category : 'instance creation' }
CELRegexStateSet class >> of: aRegex instructions: anArray previous: aCodePoint [

	^ self new setRegex: aRegex instructions: anArray previous: aCodePoint
]

{ #category : 'running' }
CELRegexStateSet >> after: aCodePoint [
	"Answer the state after one more character."

	aCodePoint < 128 ifFalse: [ ^ self computeAfter: aCodePoint ].
	^ (transitions at: aCodePoint + 1) ifNil: [ transitions at: aCodePoint + 1 put: (self computeAfter: aCodePoint) ]
]

{ #category : 'accessing' }
CELRegexStateSet >> beFinal [
	"A match was found: nothing that follows can change it."

	isFinal := true
]

{ #category : 'private' }
CELRegexStateSet >> computeAfter: aCodePoint [

	| threads nextInstructions |
	threads := self threadsBefore: aCodePoint.
	nextInstructions := OrderedCollection new.
	threads instructions do: [ :each |
			each isEnd ifTrue: [ ^ regex finalSet ].
			(each accepts: aCodePoint) ifTrue: [ nextInstructions add: each next ] ].
	^ regex setOf: nextInstructions after: aCodePoint
]

{ #category : 'testing' }
CELRegexStateSet >> isAccepting [
	"Whether there is a match if the text ends here."

	^ isAccepting ifNil: [ isAccepting := (self threadsBefore: nil) instructions anySatisfy: [ :each | each isEnd ] ]
]

{ #category : 'testing' }
CELRegexStateSet >> isDead [
	"Whether no match can come any more."

	^ instructions isEmpty and: [ isFinal not ]
]

{ #category : 'testing' }
CELRegexStateSet >> isFinal [

	^ isFinal
]

{ #category : 'initialization' }
CELRegexStateSet >> setRegex: aRegex instructions: anArray previous: aCodePoint [

	regex := aRegex.
	instructions := anArray.
	previous := aCodePoint.
	transitions := Array new: 128.
	isFinal := false
]

{ #category : 'private' }
CELRegexStateSet >> threadsBefore: aCodePoint [

	| threads |
	threads := CELRegexThreads
		           size: regex size
		           previous: previous
		           next: aCodePoint
		           position: nil.
	instructions do: [ :each | threads add: each marks: nil ].
	^ threads
]
