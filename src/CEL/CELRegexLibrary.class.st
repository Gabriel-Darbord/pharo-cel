"
I give functions that find and replace parts of a text with a regular expression: `regex.extract`, `regex.extractAll` and `regex.replace`. The language itself only has `matches`.

```smalltalk
CEL evaluate: ' regex.extract(""id:42"", ""id:([0-9]+)"").orValue(""none"") '. ""'42'""
CEL evaluate: ' regex.replace(""Ada Lovelace"", r""(\w+) (\w+)"", r""\2, \1"") '. ""'Lovelace, Ada'""
```

See CELRegex for what an expression can have.
"
Class {
	#name : 'CELRegexLibrary',
	#superclass : 'CELLibrary',
	#category : 'CEL-Library',
	#package : 'CEL',
	#tag : 'Library'
}

{ #category : 'testing' }
CELRegexLibrary class >> isExtra [

	^ true
]

{ #category : 'size rules' }
CELRegexLibrary >> extractedSize: shapes [
	"Each match is a part of the text."

	| size |
	size := shapes first size largest.
	^ {
		  (CELRange from: 0 to: size + 1).
		  (CELRange from: 0 to: size) }
]

{ #category : 'functions' }
CELRegexLibrary >> in: aString all: aPattern in: aRun [

	<cel: 'regex.extractAll(string, string) -> list<string>' cost: #patternCost: size: #extractedSize: spends: #patternGrowthCost:>
	| regex matches |
	regex := self regexWithOneGroupFor: aPattern readingTimes: aString size in: aRun.
	regex isCELValue ifFalse: [ ^ regex ].
	matches := self matchesOf: regex in: aString during: aRun.
	regex groupCount = 0 ifTrue: [ ^ matches collect: [ :match | match text ] as: Array ].
	^ ((matches collect: [ :match | match group: 1 ]) reject: [ :text | text isEmptyOrNil ]) asArray
]

{ #category : 'functions' }
CELRegexLibrary >> in: aString first: aPattern in: aRun [
	"Answer what the only group found, or the whole match if there is no group. An empty group counts as nothing."

	<cel: 'regex.extract(string, string) -> optional_type<string>' cost: #patternCost: size: #firstSizeOrLess: spends: #patternGrowthCost:>
	| regex match |
	regex := self regexWithOneGroupFor: aPattern readingTimes: aString size in: aRun.
	regex isCELValue ifFalse: [ ^ regex ].
	match := (regex firstMatchIn: aString) ifNil: [ ^ CELOptional none ].
	regex groupCount = 0 ifTrue: [ ^ CELOptional with: match text ].
	^ (match group: 1) isEmptyOrNil
		  ifTrue: [ CELOptional none ]
		  ifFalse: [ CELOptional with: (match group: 1) ]
]

{ #category : 'functions' }
CELRegexLibrary >> in: aString replace: aPattern with: aReplacement in: aRun [

	<cel: 'regex.replace(string, string, string) -> string' cost: #patternCost: size: #replacedSize: spends: #replacementCost:>
	^ self
		  in: aString
		  replace: aPattern
		  with: aReplacement
		  times: -1
		  in: aRun
]

{ #category : 'functions' }
CELRegexLibrary >> in: aString replace: aPattern with: aReplacement times: anInteger in: aRun [
	"A negative number of times stands for all."

	<cel: 'regex.replace(string, string, string, int) -> string' cost: #patternCost: size: #replacedSize: spends: #replacementCost:>
	| regex matches parts position |
	regex := self regexFor: aPattern readingTimes: aString size in: aRun.
	regex isCELValue ifFalse: [ ^ regex ].
	matches := self matchesOf: regex in: aString during: aRun.
	anInteger negative ifFalse: [ matches := matches first: (anInteger min: matches size) ].
	matches ifEmpty: [ ^ aString ].
	parts := self partsOf: aReplacement groupCount: regex groupCount.
	parts isCELValue ifFalse: [ ^ parts ].
	position := 1.
	^ String new: aString size streamContents: [ :stream |
			  matches do: [ :match |
					  stream next: match start - position putAll: aString startingAt: position.
					  self
						  write: parts
						  of: match
						  on: stream
						  in: aRun.
					  position := match end ].
			  stream next: aString size + 1 - position putAll: aString startingAt: position ]
]

{ #category : 'private' }
CELRegexLibrary >> matchesOf: aRegex in: aString during: aRun [
	"The cost of the call pays for reading each character twice: as a part of a match, and to see that a match has ended. A few patterns, such as `a(.*b)?`, read the rest of the text again after each match, and that is counted here. A replacement can name the groups 0 to 9 only."

	| search count each |
	count := 0.
	each := (self costOfReading: 0 with: aRegex size) ceiling - aRegex size max: 1.
	search := CELRegexSearch for: aRegex in: aString.
	search groupCount: (aRegex groupCount min: 9).
	search meter: [
			count := count + 1.
			count > (aString size + 1 * 2) ifTrue: [ aRun spend: each ] ].
	^ search allMatches
]

{ #category : 'evaluating' }
CELRegexLibrary >> partsOf: aReplacement groupCount: anInteger [
	"Answer texts, and numbers of groups for `\\0` to `\\9`. A backslash is written as two."

	| parts stream |
	parts := OrderedCollection new.
	stream := aReplacement readStream.
	[ stream atEnd ] whileFalse: [
			| text character |
			text := self readTextFrom: stream.
			text ifNotEmpty: [ parts add: text ].
			stream atEnd ifFalse: [
					stream next.
					character := stream next.
					character = $\
						ifTrue: [ parts add: '\' ]
						ifFalse: [
								(character isNotNil and: [ character between: $0 and: $9 ]) ifFalse: [
									^ self invalid: 'In a replacement, a digit or another backslash must follow a backslash' ].
								character digitValue > anInteger ifTrue: [
										^ self invalid: ('The replacement uses the group {1}, but the regular expression has {2}' format: {
													   character asString.
													   anInteger }) ].
								parts add: character digitValue ] ] ].
	^ parts
]

{ #category : 'evaluating' }
CELRegexLibrary >> readTextFrom: aStream [
	"Stop before a backslash."

	^ String streamContents: [ :text | [ aStream atEnd or: [ aStream peek = $\ ] ] whileFalse: [ text nextPut: aStream next ] ]
]

{ #category : 'evaluating' }
CELRegexLibrary >> regexWithOneGroupFor: aPattern readingTimes: anInteger in: aRun [

	| regex |
	regex := self regexFor: aPattern readingTimes: anInteger in: aRun.
	regex isCELValue ifFalse: [ ^ regex ].
	^ regex groupCount > 1
		  ifTrue: [ self invalid: 'The regular expression has more than one group' ]
		  ifFalse: [ regex ]
]

{ #category : 'size rules' }
CELRegexLibrary >> replacedSize: shapes [
	"A reference such as `\0` in the replacement can stand for the whole text."

	| text replacement references |
	text := self firstSizeOrLess: shapes.
	replacement := shapes third size.
	references := replacement isLimited
		              ifTrue: [ replacement largest // 2 ]
		              ifFalse: [ replacement ].
	^ (text + (text + 1 * (replacement + (text * references)))) orNothing
]

{ #category : 'spending rules' }
CELRegexLibrary >> replacementCost: shapes [
	"Each match writes the parts of the replacement."

	^ (self patternGrowthCost: shapes) + (shapes first size + 1 * shapes third size) + ((self replacedSize: shapes) * 0.1)
]

{ #category : 'evaluating' }
CELRegexLibrary >> write: parts of: aMatch on: aStream in: aRun [

	parts do: [ :part |
			| text |
			text := part isInteger
				        ifTrue: [ (aMatch group: part) ifNil: [ '' ] ]
				        ifFalse: [ part ].
			aRun spend: text size + 9 // 10.
			aStream << text ]
]
