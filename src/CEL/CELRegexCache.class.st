"
I keep the regular expressions that a rule used last, because most rules use the same ones each time. Several processes can ask me at the same time.

```smalltalk
(CELRegexCache new regexFor: 'a+') matches: 'caat' ""true""
```
"
Class {
	#name : 'CELRegexCache',
	#superclass : 'Object',
	#instVars : [
		'regexes',
		'mutex'
	],
	#category : 'CEL-Regex',
	#package : 'CEL',
	#tag : 'Regex'
}

{ #category : 'private' }
CELRegexCache >> find: aString [

	^ mutex critical: [ regexes detect: [ :each | each pattern = aString ] ifNone: [ nil ] ]
]

{ #category : 'initialization' }
CELRegexCache >> initialize [

	super initialize.
	regexes := OrderedCollection new.
	mutex := Mutex new
]

{ #category : 'accessing' }
CELRegexCache >> maximumSize [

	^ 20
]

{ #category : 'accessing' }
CELRegexCache >> regexFor: aString [
	"Signal a CELRegexError if the text is not a regular expression."

	| regex |
	regex := self find: aString.
	regex ifNotNil: [ ^ regex ].
	regex := CELRegex on: aString.
	mutex critical: [
			regexes size >= self maximumSize ifTrue: [ regexes removeFirst ].
			regexes addLast: regex ].
	^ regex
]
