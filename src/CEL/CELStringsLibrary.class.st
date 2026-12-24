"
I give functions of texts: `charAt`, `indexOf`, `lastIndexOf`, `substring`, `replace`, `split`, `join`, `trim`, `reverse`, `lowerAscii`, `upperAscii`, `format` and `strings.quote`.

```smalltalk
CEL evaluate: ' "" a,b "" .trim().split("","") '. ""#('a' 'b')""
CEL evaluate: ' ""%s is %.1f years old"".format([""Ada"", 36.25]) '. ""'Ada is 36.2 years old'""
```

A position counts characters, and the first one is 0. A position outside of the text is an error.
"
Class {
	#name : 'CELStringsLibrary',
	#superclass : 'CELLibrary',
	#instVars : [
		'escapes'
	],
	#category : 'CEL-Library',
	#package : 'CEL',
	#tag : 'Library'
}

{ #category : 'testing' }
CELStringsLibrary class >> isExtra [

	^ true
]

{ #category : 'evaluating' }
CELStringsLibrary >> escapes [
	"The letter that stands for a character after a backslash."

	^ escapes ifNil: [
			  escapes := Dictionary new.
			  #( 7 8 12 10 13 9 11 ) with: 'abfnrtv' do: [ :code :letter | escapes at: (Character value: code) put: letter ].
			  escapes
				  at: $\ put: $\;
				  at: $" put: $";
				  yourself ]
]

{ #category : 'functions' }
CELStringsLibrary >> format: aString with: aCollection in: aRun [

	<cel: 'string.format(list<dyn>) -> string' cost: #textCost: size: #formattedSize: spends: #formattingCost:>
	^ CELFormatter format: aString with: aCollection in: aRun
]

{ #category : 'size rules' }
CELStringsLibrary >> formattedSize: shapes [
	"A cost of one stands for ten characters."

	^ CELRange from: 0 to: (shapes second textCost * 10 + shapes first size) largest
]

{ #category : 'spending rules' }
CELStringsLibrary >> formattingCost: shapes [

	^ shapes second textCost
]

{ #category : 'functions' }
CELStringsLibrary >> inLowercase: aString [
	"Only the letters from A to Z change."

	<cel: 'string.lowerAscii() -> string' cost: #newTextCost: size: #firstSize:>
	^ aString collect: [ :character |
			  (character between: $A and: $Z)
				  ifTrue: [ Character value: character asInteger + 32 ]
				  ifFalse: [ character ] ]
]

{ #category : 'functions' }
CELStringsLibrary >> inUppercase: aString [
	"Only the letters from a to z change."

	<cel: 'string.upperAscii() -> string' cost: #newTextCost: size: #firstSize:>
	^ aString collect: [ :character |
			  (character between: $a and: $z)
				  ifTrue: [ Character value: character asInteger - 32 ]
				  ifFalse: [ character ] ]
]

{ #category : 'evaluating' }
CELStringsLibrary >> isSpace: anInteger [
	"The characters that Unicode calls white space. Characters without a width are not among them."

	anInteger < 256 ifTrue: [ ^ (anInteger between: 9 and: 13) or: [ #( 16r20 16r85 16rA0 ) includes: anInteger ] ].
	^ (anInteger between: 16r2000 and: 16r200A) or: [ #( 16r1680 16r2028 16r2029 16r202F 16r205F 16r3000 ) includes: anInteger ]
]

{ #category : 'functions' }
CELStringsLibrary >> join: aCollection in: aRun [

	<cel: 'list<string>.join() -> string' cost: #firstPlusOneCost: size: #joinedSize: spends: #joiningCost:>
	^ self join: aCollection with: '' in: aRun
]

{ #category : 'functions' }
CELStringsLibrary >> join: aCollection with: aSeparator in: aRun [

	<cel: 'list<string>.join(string) -> string' cost: #firstPlusOneCost: size: #joinedSize: spends: #joiningCost:>
	^ String streamContents: [ :stream |
			  1 to: aCollection size do: [ :index |
					  | text |
					  text := self element: index of: aCollection in: aRun.
					  text celType == CELType string ifFalse: [ ^ CELFailure noOverloadOf: 'join' for: { text celType } ].
					  aRun spend: text size + aSeparator size + 9 // 10.
					  index > 1 ifTrue: [ stream << aSeparator ].
					  stream << text ] ]
]

{ #category : 'size rules' }
CELStringsLibrary >> joinedSize: shapes [

	| separator |
	separator := shapes size = 1
		             ifTrue: [ 0 ]
		             ifFalse: [ shapes second size ].
	^ CELRange from: 0 to: (shapes first elements size + separator * shapes first size) largest
]

{ #category : 'spending rules' }
CELStringsLibrary >> joiningCost: shapes [

	^ (self joinedSize: shapes) * 0.1 + shapes first size
]

{ #category : 'costs' }
CELStringsLibrary >> newTextCost: sizes [
	"The cost of reading a text once and writing another one of its size."

	^ sizes first * 0.2
]

{ #category : 'evaluating' }
CELStringsLibrary >> noPosition: anInteger in: aString [

	^ CELFailure kind: #indexOutOfBounds message: ('The position {1} is outside of a text of size {2}' format: {
				   anInteger.
				   aString size })
]

{ #category : 'size rules' }
CELStringsLibrary >> oneOrLess: shapes [

	^ CELRange from: 0 to: 1
]

{ #category : 'functions' }
CELStringsLibrary >> quote: aString [
	"Answer the text as it can be written between quotation marks in a rule."

	<cel: 'strings.quote(string) -> string' cost: #newTextCost: size: #quotedSize:>
	| table |
	table := self escapes.
	^ String new: aString size + 2 streamContents: [ :stream |
			  stream nextPut: $".
			  aString do: [ :character |
					  (table at: character ifAbsent: [ nil ]) ifNil: [ stream nextPut: character ] ifNotNil: [ :escape |
							  stream
								  nextPut: $\;
								  nextPut: escape ] ].
			  stream nextPut: $" ]
]

{ #category : 'size rules' }
CELStringsLibrary >> quotedSize: shapes [

	| size |
	size := shapes first size.
	^ CELRange from: size smallest + 2 to: size largest * 2 + 2
]

{ #category : 'size rules' }
CELStringsLibrary >> replacedSize: shapes [

	| text |
	text := shapes first size largest.
	^ CELRange from: 0 to: text + 1 * (shapes third size largest + 1)
]

{ #category : 'spending rules' }
CELStringsLibrary >> replacementCost: shapes [

	^ ((self replacedSize: shapes) + shapes first size) * 0.1 + 1
]

{ #category : 'functions' }
CELStringsLibrary >> reverseText: aString [

	<cel: 'string.reverse() -> string' cost: #newTextCost: size: #firstSize:>
	^ aString reversed
]

{ #category : 'functions' }
CELStringsLibrary >> split: aString at: aSeparator in: aRun [

	<cel: 'string.split(string) -> list<string>' cost: #splitCost: size: #splitSize: spends: #splittingCost:>
	^ self
		  split: aString
		  at: aSeparator
		  parts: -1
		  in: aRun
]

{ #category : 'functions' }
CELStringsLibrary >> split: aString at: aSeparator parts: anInteger in: aRun [
	"The last part has all that is left. A negative number of parts stands for all."

	<cel: 'string.split(string, int) -> list<string>' cost: #splitCost: size: #splitSize: spends: #splittingCost:>
	| starts position parts |
	anInteger = 0 ifTrue: [ ^ #(  ) ].
	starts := self startsOf: aSeparator in: aString atMost: (anInteger negative
			           ifTrue: [ aString size ]
			           ifFalse: [ anInteger - 1 ]).
	aSeparator ifEmpty: [
			aString ifEmpty: [ ^ #(  ) ].
			starts := (starts collect: [ :start | start + 1 ]) select: [ :start | start <= aString size ] ].
	aRun spend: starts size.
	position := 1.
	parts := OrderedCollection new: starts size + 1.
	starts do: [ :start |
			parts add: (aString copyFrom: position to: start - 1).
			position := start + aSeparator size ].
	parts add: (aString copyFrom: position to: aString size).
	^ parts asArray
]

{ #category : 'costs' }
CELStringsLibrary >> splitCost: sizes [

	^ (self productOfTextsCost: sizes) + (sizes first * 0.1) + 1
]

{ #category : 'size rules' }
CELStringsLibrary >> splitSize: shapes [

	| text |
	text := shapes first size largest.
	^ {
		  (CELRange from: 0 to: text + 1).
		  (CELRange from: 0 to: text) }
]

{ #category : 'spending rules' }
CELStringsLibrary >> splittingCost: shapes [

	^ shapes first size + 1
]

{ #category : 'evaluating' }
CELStringsLibrary >> startsOf: aPart in: aString atMost: anInteger [

	| starts index |
	aPart ifEmpty: [ ^ 1 to: (anInteger min: aString size + 1) ].
	starts := OrderedCollection new.
	index := 1.
	[ starts size < anInteger ] whileTrue: [
			index := aString findString: aPart startingAt: index.
			index = 0 ifTrue: [ ^ starts ].
			starts add: index.
			index := index + aPart size ].
	^ starts
]

{ #category : 'functions' }
CELStringsLibrary >> text: aString characterAt: anInteger [
	"The position after the last character gives an empty text."

	<cel: 'string.charAt(int) -> string' cost: nil size: #oneOrLess:>
	anInteger = aString size ifTrue: [ ^ '' ].
	^ (anInteger between: 0 and: aString size - 1)
		  ifTrue: [ (aString at: anInteger + 1) asString ]
		  ifFalse: [ self noPosition: anInteger in: aString ]
]

{ #category : 'functions' }
CELStringsLibrary >> text: aString from: start [

	<cel: 'string.substring(int) -> string' cost: #textCost: size: #firstSizeOrLess:>
	^ self text: aString from: start to: aString size
]

{ #category : 'functions' }
CELStringsLibrary >> text: aString from: start to: end [
	"The character at the end position is not in the answer."

	<cel: 'string.substring(int, int) -> string' cost: #textCost: size: #firstSizeOrLess:>
	(start between: 0 and: aString size) ifFalse: [ ^ self noPosition: start in: aString ].
	(end between: 0 and: aString size) ifFalse: [ ^ self noPosition: end in: aString ].
	start > end ifTrue: [
			^ CELFailure kind: #indexOutOfBounds message: ('A text cannot begin at {1} and end at {2}' format: {
						   start.
						   end }) ].
	^ aString copyFrom: start + 1 to: end
]

{ #category : 'evaluating' }
CELStringsLibrary >> text: aString has: anotherString at: anInteger [

	1 to: anotherString size do: [ :index | (aString at: anInteger + index - 1) = (anotherString at: index) ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'functions' }
CELStringsLibrary >> text: aString indexOf: anotherString [

	<cel: 'string.indexOf(string) -> int' cost: #productOfTextsCost:>
	^ self text: aString indexOf: anotherString from: 0
]

{ #category : 'functions' }
CELStringsLibrary >> text: aString indexOf: anotherString from: anInteger [

	<cel: 'string.indexOf(string, int) -> int' cost: #productOfTextsCost:>
	(anInteger between: 0 and: aString size) ifFalse: [ ^ self noPosition: anInteger in: aString ].
	anotherString ifEmpty: [ ^ anInteger ].
	^ (aString findString: anotherString startingAt: anInteger + 1) - 1
]

{ #category : 'functions' }
CELStringsLibrary >> text: aString lastIndexOf: anotherString [

	<cel: 'string.lastIndexOf(string) -> int' cost: #productOfTextsCost:>
	^ self text: aString lastIndexOf: anotherString from: aString size
]

{ #category : 'functions' }
CELStringsLibrary >> text: aString lastIndexOf: anotherString from: anInteger [
	"The text that is found begins at the position or before it."

	<cel: 'string.lastIndexOf(string, int) -> int' cost: #productOfTextsCost:>
	(anInteger between: 0 and: aString size) ifFalse: [ ^ self noPosition: anInteger in: aString ].
	(anInteger min: aString size - anotherString size) + 1 to: 1 by: -1 do: [ :index |
	(self text: aString has: anotherString at: index) ifTrue: [ ^ index - 1 ] ].
	^ -1
]

{ #category : 'functions' }
CELStringsLibrary >> text: aString replace: old with: new in: aRun [

	<cel: 'string.replace(string, string) -> string' cost: #productOfTextsCost: size: #replacedSize: spends: #replacementCost:>
	^ self
		  text: aString
		  replace: old
		  with: new
		  times: -1
		  in: aRun
]

{ #category : 'functions' }
CELStringsLibrary >> text: aString replace: old with: new times: anInteger in: aRun [
	"A negative number of times stands for all. An empty text is found before each character and at the end."

	<cel: 'string.replace(string, string, int) -> string' cost: #productOfTextsCost: size: #replacedSize: spends: #replacementCost:>
	| starts position |
	starts := self startsOf: old in: aString atMost: (anInteger negative
			           ifTrue: [ aString size + 1 ]
			           ifFalse: [ anInteger ]).
	starts ifEmpty: [ ^ aString ].
	aRun spend: aString size + (starts size * new size) + 9 // 10.
	position := 1.
	^ String new: aString size + (starts size * (new size - old size)) streamContents: [ :stream |
			  starts do: [ :start |
					  stream
						  next: start - position putAll: aString startingAt: position;
						  << new.
					  position := start + old size ].
			  stream next: aString size + 1 - position putAll: aString startingAt: position ]
]

{ #category : 'functions' }
CELStringsLibrary >> trim: aString [

	<cel: 'string.trim() -> string' cost: #newTextCost: size: #firstSizeOrLess:>
	^ aString trimBoth: [ :character | self isSpace: character codePoint ]
]
