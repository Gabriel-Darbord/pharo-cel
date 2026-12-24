"
I look for a match and for the positions of its groups. I follow all the ways at the same time, the one that the pattern prefers first.

```smalltalk
(CELRegexSearch for: (CELRegex on: 'a+') in: 'caat') allMatches size ""1""
```
"
Class {
	#name : 'CELRegexSearch',
	#superclass : 'Object',
	#instVars : [
		'regex',
		'text',
		'meter',
		'groupCount'
	],
	#category : 'CEL-Regex',
	#package : 'CEL',
	#tag : 'Regex'
}

{ #category : 'instance creation' }
CELRegexSearch class >> for: aRegex in: aString [

	^ self new setRegex: aRegex text: aString
]

{ #category : 'searching' }
CELRegexSearch >> allMatches [
	"Answer the matches that do not overlap. An empty match just after another match does not count."

	| matches position lastEnd |
	matches := OrderedCollection new.
	position := 1.
	lastEnd := 0.
	[ position <= (text size + 1) ] whileTrue: [
			| match |
			match := (self matchFrom: position) ifNil: [ ^ matches ].
			(match isEmpty and: [ match end = lastEnd ]) ifFalse: [ matches add: match ].
			position := match end = position
				            ifTrue: [ position + 1 ]
				            ifFalse: [ match end ].
			lastEnd := match end ].
	^ matches
]

{ #category : 'private' }
CELRegexSearch >> codePointAt: anInteger [

	^ (text at: anInteger ifAbsent: [ ^ nil ]) asInteger
]

{ #category : 'accessing' }
CELRegexSearch >> groupCount: anInteger [
	"How many groups somebody will ask my matches for. Each thread keeps the positions of so many groups. Without me it keeps those of all groups, and then the time grows with the square of their number."

	groupCount := anInteger
]

{ #category : 'searching' }
CELRegexSearch >> matchFrom: anInteger [
	"Answer the first match that begins at this index or later, or nil."

	| position ways found |
	ways := #(  ).
	found := nil.
	position := anInteger.
	[
		| threads |
		threads := self threadsAt: position.
		ways do: [ :way | threads add: way key marks: way value ].
		(found isNil and: [ position = 1 or: [ regex isAnchored not ] ]) ifTrue: [
			threads add: regex start marks: (Array new: groupCount + 1 * 2) ].
		ways := self waysAfter: threads ifFound: [ :marks | found := marks ].
		meter ifNotNil: [ meter value ].
		position := position + 1.
		position > (text size + 1) or: [ ways isEmpty and: [ found isNotNil or: [ regex isAnchored ] ] ] ] whileFalse.
	^ found ifNotNil: [ CELRegexMatch text: text marks: found ]
]

{ #category : 'accessing' }
CELRegexSearch >> meter: aBlock [
	"The block is evaluated for each character that I look at. It can end the search with a signal."

	meter := aBlock
]

{ #category : 'initialization' }
CELRegexSearch >> setRegex: aRegex text: aString [

	regex := aRegex.
	groupCount := aRegex groupCount.
	text := aString
]

{ #category : 'private' }
CELRegexSearch >> threadsAt: aPosition [

	^ CELRegexThreads
		  size: regex size
		  previous: (self codePointAt: aPosition - 1)
		  next: (self codePointAt: aPosition)
		  position: aPosition
]

{ #category : 'private' }
CELRegexSearch >> waysAfter: threads ifFound: aBlock [
	"Answer the instructions that can come after the next character, each with its marks. When a thread is at the end, those that are less preferred do not count any more."

	| ways next |
	ways := OrderedCollection new.
	next := threads next.
	threads do: [ :instruction :marks |
			instruction isEnd ifTrue: [
					aBlock value: marks.
					^ ways ].
			(next isNotNil and: [ instruction accepts: next ]) ifTrue: [ ways add: instruction next -> marks ] ].
	^ ways
]
