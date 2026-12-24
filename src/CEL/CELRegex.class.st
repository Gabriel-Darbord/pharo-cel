"
I am a regular expression in the syntax of RE2, which is the one that CEL asks for. I am not a wrapper: Pharo's own engine tries one way after the other, so a rule of a stranger such as `""aaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"".matches(""(a+)+b"")` would never end there. I follow all the ways at the same time, and look at each character of the text once.

```smalltalk
(CELRegex on: '^[a-z]+$') matches: 'abc'. ""true""
(CELRegex on: '(\w+)@(\w+)') firstMatchIn: 'me: ada@home'. ""a CELRegexMatch(ada@home)""
(CELRegex on: '(a+)+b') matches: (String new: 100000 withAll: $a) ""false""
```

- `matches:` only wants to know whether there is a match. I keep a CELRegexStateSet for each set of ways that a text led to, with what follows for each character. So a pattern that is used often becomes a table.
- The other messages need the positions of the groups. A CELRegexSearch finds them.

There are no references to a group and no looking around, because they cannot be done in linear time. `\p{...}` knows the categories of Unicode but not its scripts.
"
Class {
	#name : 'CELRegex',
	#superclass : 'Object',
	#instVars : [
		'pattern',
		'start',
		'size',
		'groupNames',
		'isAnchored',
		'stateSets',
		'firstSet',
		'mutex',
		'hasAssertions',
		'finalSet'
	],
	#category : 'CEL-Regex',
	#package : 'CEL',
	#tag : 'Regex'
}

{ #category : 'accessing' }
CELRegex class >> excessOf: anInteger in: aString [
	"Each character makes one instruction at most, unless it is repeated. Three more are always there."

	^ anInteger - 3 - aString size max: 0
]

{ #category : 'accessing' }
CELRegex class >> excessSizeOf: aString [
	"Answer what #excessSize of my instance for this pattern would be, without building it: `(a{99}){99}` is short, and has thousands of instructions. Answer 0 if there is no such instance."

	| size |
	size := [ CELRegexBuilder sizeFor: (CELRegexParser new parse: aString) ]
		        on: CELRegexError
		        do: [ ^ 0 ].
	^ size > self maximumSize
		  ifTrue: [ 0 ]
		  ifFalse: [ self excessOf: size in: aString ]
]

{ #category : 'accessing' }
CELRegex class >> maximumSize [
	"How many instructions a regular expression can become."

	^ 10000
]

{ #category : 'accessing' }
CELRegex class >> maximumStateSets [
	"When there are more, all of them are forgotten and made again as needed."

	^ 256
]

{ #category : 'instance creation' }
CELRegex class >> on: aString [
	"Signal a CELRegexError if the text is not a regular expression."

	^ self new setPattern: aString
]

{ #category : 'matching' }
CELRegex >> allMatchesIn: aString [

	^ (CELRegexSearch for: self in: aString) allMatches
]

{ #category : 'accessing' }
CELRegex >> excessSize [
	"How many instructions I have more than the length of my pattern lets one expect. Only a repetition such as `a{1000}` makes them."

	^ self class excessOf: size in: pattern
]

{ #category : 'private - states' }
CELRegex >> finalSet [

	^ finalSet
]

{ #category : 'matching' }
CELRegex >> firstMatchIn: aString [
	"Answer a CELRegexMatch, or nil."

	^ (CELRegexSearch for: self in: aString) matchFrom: 1
]

{ #category : 'private - states' }
CELRegex >> forgetStateSets [

	stateSets := Dictionary new.
	firstSet := CELRegexStateSet of: self instructions: { start } previous: nil
]

{ #category : 'accessing' }
CELRegex >> groupCount [

	^ groupNames size
]

{ #category : 'accessing' }
CELRegex >> groupNames [

	^ groupNames
]

{ #category : 'testing' }
CELRegex >> isAnchored [
	"Whether I can match only at the beginning of a text."

	^ isAnchored
]

{ #category : 'private - states' }
CELRegex >> kindOf: aCodePoint [
	"What counts for `^` and `\b` is only what kind of character comes before them. One character stands for all of its kind."

	hasAssertions ifFalse: [ ^ 32 ].
	aCodePoint = 10 ifTrue: [ ^ 10 ].
	^ (CELRegexAssertion isWord: aCodePoint)
		  ifTrue: [ 97 ]
		  ifFalse: [ 32 ]
]

{ #category : 'matching' }
CELRegex >> matches: aString [
	"Answer whether I match a part of the text."

	| state |
	state := firstSet.
	1 to: aString size do: [ :index |
			state := state after: (aString at: index) asInteger.
			state isFinal ifTrue: [ ^ true ].
			state isDead ifTrue: [ ^ false ] ].
	^ state isAccepting
]

{ #category : 'accessing' }
CELRegex >> pattern [

	^ pattern
]

{ #category : 'printing' }
CELRegex >> printOn: aStream [

	super printOn: aStream.
	aStream << '(' << pattern << ')'
]

{ #category : 'private - states' }
CELRegex >> setOf: instructions after: aCodePoint [
	"Answer the state with these instructions. The same ones give the same state, so that my table stays small. Another process can be here too."

	| possible previous key |
	possible := isAnchored
		            ifTrue: [ instructions ]
		            ifFalse: [ instructions copyWith: start ].
	previous := self kindOf: aCodePoint.
	key := (possible collect: [ :each | each index ] as: Set) asArray sort copyWith: previous.
	^ mutex critical: [
			  stateSets size > self class maximumStateSets ifTrue: [ self forgetStateSets ].
			  stateSets at: key ifAbsentPut: [ CELRegexStateSet of: self instructions: possible asArray previous: previous ] ]
]

{ #category : 'initialization' }
CELRegex >> setPattern: aString [
	"The pattern is copied. I can live longer than one evaluation, and the text can be one of the program, which may change it."

	| parser node builder |
	pattern := aString copy.
	parser := CELRegexParser new.
	node := parser parse: aString.
	groupNames := parser groupNames asArray.
	isAnchored := node isBeginOfText.
	builder := CELRegexBuilder new.
	start := builder programFor: node.
	size := builder size.
	hasAssertions := builder hasAssertions.
	mutex := Mutex new.
	finalSet := (CELRegexStateSet of: self instructions: #(  ) previous: nil)
		            beFinal;
		            yourself.
	self forgetStateSets
]

{ #category : 'accessing' }
CELRegex >> size [
	"The number of my instructions. The time for one character grows with it."

	^ size
]

{ #category : 'accessing' }
CELRegex >> start [
	"My first instruction."

	^ start
]
