"
I am what is known about the size of a value before a rule runs. A CELCostEstimator gives one to each part of a rule. My subclasses say what it costs to compare such a value, to write it as a text, and to hand it over to the program, in the worst case.

```smalltalk
(CELListShape size: (CELRange from: 0 to: 10) elements: (CELTextShape size: (CELRange from: 0 to: 50))) equalityCost ""0 to 60.0""
```
"
Class {
	#name : 'CELShape',
	#superclass : 'Object',
	#instVars : [
		'size',
		'constant',
		'patternGrowth'
	],
	#category : 'CEL-Limits',
	#package : 'CEL',
	#tag : 'Limits'
}

{ #category : 'instance creation' }
CELShape class >> ofLiteral: aValue [
	"Numbers and texts are remembered, because the cost of some functions depends on the value: `lists.range(10)`."

	| type |
	type := aValue celType.
	^ ((type == CELType string or: [ type == CELType bytes ])
		   ifTrue: [ CELTextShape size: (CELRange exactly: aValue size) ]
		   ifFalse: [ CELSingleShape new ]) constant: aValue
]

{ #category : 'instance creation' }
CELShape class >> size: aRange [

	^ self new size: aRange
]

{ #category : 'merging' }
CELShape >> addedTo: anEitherShape [

	^ anEitherShape with: self
]

{ #category : 'initialization' }
CELShape >> constant: aValue [

	constant := aValue
]

{ #category : 'accessing' }
CELShape >> constantOf: aType [
	"The number or the text that I am, or nil if it is not known, or if it is of another type: `dyn(1).matches(...)`."

	^ constant ifNotNil: [ constant celType == aType ifTrue: [ constant ] ]
]

{ #category : 'accessing' }
CELShape >> contents [
	"The shape of what an optional value holds, if I can be one."

	^ self
]

{ #category : 'costs' }
CELShape >> costOfReading: aName [
	"A CELRange for what it costs to get the field, beside the cost of the step. Only objects of the program answer something that must be converted."

	^ CELRange exactly: 0
]

{ #category : 'accessing' }
CELShape >> elements [
	"The shape of what is inside of me, if I can be a list or a map."

	^ CELUnknownShape new
]

{ #category : 'costs' }
CELShape >> equalityCost [
	"A CELRange for what a comparison of me with something else spends, beside the cost of the call."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
CELShape >> fieldNamed: aName [

	^ self elements
]

{ #category : 'accessing' }
CELShape >> firstVariable [
	"The shape of the variable of a macro that has two of them: the position in a list, or the key in a map."

	^ self keys
]

{ #category : 'initialization' }
CELShape >> initialize [

	super initialize.
	size := CELRange exactly: 1
]

{ #category : 'accessing' }
CELShape >> keys [

	^ CELUnknownShape new
]

{ #category : 'costs' }
CELShape >> keysCost [
	"A CELRange for what it costs to get my keys before a macro goes through them."

	^ CELRange exactly: 0
]

{ #category : 'merging' }
CELShape >> mergedWith: aShape [
	"The other is of my class."

	^ self class size: (size or: aShape size)
]

{ #category : 'accessing' }
CELShape >> onlyVariable [
	"The shape of the variable of a macro that has one: an element of a list, or a key of a map."

	^ self elements or: self keys
]

{ #category : 'merging' }
CELShape >> or: aShape [
	"Answer a shape that is right for me and for the other."

	^ self class = aShape class
		  ifTrue: [ self mergedWith: aShape ]
		  ifFalse: [ aShape orDifferent: self ]
]

{ #category : 'merging' }
CELShape >> orDifferent: aShape [
	"The other is of another class than I am."

	^ CELEitherShape of: {
			  aShape.
			  self }
]

{ #category : 'costs' }
CELShape >> packingCost [
	"A CELRange for what it costs to put me into a `google.protobuf.Any`. A list or a map becomes JSON, which costs less than to write it as a text."

	^ self zeroTo: self textCost
]

{ #category : 'costs' }
CELShape >> patternGrowth [
	"A CELRange for how many instructions I have more than characters, as a regular expression. A pattern that is not known can be as large as the library allows. I remember it, because a rule can use the same text thousands of times."

	^ patternGrowth ifNil: [
			  patternGrowth := (self constantOf: CELType string)
				                   ifNil: [ CELRange from: 0 to: CELRegex maximumSize ]
				                   ifNotNil: [ :text | CELRange exactly: (CELRegex excessSizeOf: text) ] ]
]

{ #category : 'costs' }
CELShape >> readingCost [
	"A CELRange for what it costs to read me from an object of the program, when it holds a set for a list, or numbers to convert."

	^ CELRange exactly: 0
]

{ #category : 'accessing' }
CELShape >> size [
	"A CELRange for what a rule on costs gets as my size."

	^ size
]

{ #category : 'initialization' }
CELShape >> size: aRange [

	size := aRange
]

{ #category : 'costs' }
CELShape >> textCost [
	"A CELRange for what `format` spends to write me."

	^ self subclassResponsibility
]

{ #category : 'costs' }
CELShape >> weight [
	"A CELRange for what it costs to hand me over to the program as an object of Pharo."

	^ self subclassResponsibility
]

{ #category : 'private' }
CELShape >> zeroTo: aRange [

	^ CELRange from: 0 to: aRange largest
]
