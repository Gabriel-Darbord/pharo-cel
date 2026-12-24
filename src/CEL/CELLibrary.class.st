"
I am a set of functions that rules can call. A subclass writes each one as a method, with a pragma that gives its name and its types.

```smalltalk
plus: aString with: anotherString
	<cel: 'string.plus(string) -> string' cost: #textCost:>
	^ aString , anotherString
```

- A method can have several pragmas `cel:`, one for each combination of types.
- Its arguments and its result are values of CEL: an unsigned number is a CELUnsigned, a list is any sequenceable collection, a map is a CELMap. The elements of a list are read with `celElementAt:in:`.
- A method with one argument more than its signature gets the CELRun last.
- Instead of a value it can answer a CELFailure.
- `cost:` names a message of mine that takes the sizes of the arguments and answers what the call costs. Without it a call costs 1. `size:` does the same for the size of the result. Both use only `+`, `*` and `max:`, because the sizes are ranges when a cost is estimated before a rule runs.
- The pragma `celRuntime:` is for types that work when a rule runs, but that the type checker refuses.
"
Class {
	#name : 'CELLibrary',
	#superclass : 'Object',
	#instVars : [
		'functions'
	],
	#classInstVars : [
		'default'
	],
	#category : 'CEL-Library',
	#package : 'CEL',
	#tag : 'Library'
}

{ #category : 'accessing' }
CELLibrary class >> default [
	"Answer the only instance that environments need. It reads its pragmas once: send `reset` after a change of its methods."

	^ default ifNil: [ default := self new ]
]

{ #category : 'accessing' }
CELLibrary class >> extensions [
	"Answer the libraries that are not in every environment."

	^ self allSubclasses select: [ :class | class isExtra ]
]

{ #category : 'class initialization' }
CELLibrary class >> forgetDefault [

	default := nil
]

{ #category : 'testing' }
CELLibrary class >> isExtra [

	"Whether `CELEnvironment extended` adds me."

	^ false
]

{ #category : 'class initialization' }
CELLibrary class >> reset [

	<script>
	self allSubclasses do: [ :class | class forgetDefault ]
]

{ #category : 'costs' }
CELLibrary >> bothTextsCost: sizes [

	^ sizes first + sizes second * 0.1
]

{ #category : 'values' }
CELLibrary >> element: anInteger of: aCollection in: aRun [

	^ aRun require: (aCollection celElementAt: anInteger in: aRun)
]

{ #category : 'costs' }
CELLibrary >> firstPlusOneCost: sizes [

	^ sizes first + 1
]

{ #category : 'costs' }
CELLibrary >> firstSize: sizes [

	^ sizes first
]

{ #category : 'sizes' }
CELLibrary >> firstSizeOrLess: sizes [

	^ CELRange from: 0 to: sizes first largest
]

{ #category : 'accessing' }
CELLibrary >> functions [
	"Answer a CELFunction for each name in my pragmas."

	^ functions ifNil: [
			  functions := (self overloads groupedBy: [ :overload | overload functionName ]) associations
				               collect: [ :each | CELFunction named: each key overloads: each value ]
				               as: Array ]
]

{ #category : 'private' }
CELLibrary >> implementationFor: anOverload in: aMethod [

	| class |
	class := aMethod numArgs > anOverload parameterTypes size
		         ifTrue: [ CELRunMethodImplementation ]
		         ifFalse: [ CELMethodImplementation ].
	^ class library: self selector: aMethod selector
]

{ #category : 'values' }
CELLibrary >> invalid: aString [
	"Answer the error of a function whose arguments have the right types, but not values that it can take."

	^ CELFailure kind: #invalidArgument message: aString
]

{ #category : 'values' }
CELLibrary >> list: aCollection hasSameElementsAs: anotherCollection in: aRun [

	^ (self list: aCollection includesAll: anotherCollection in: aRun) and: [
		  self list: anotherCollection includesAll: aCollection in: aRun ]
]

{ #category : 'values' }
CELLibrary >> list: aCollection includes: aValue in: aRun [

	1 to: aCollection size do: [ :index |
	((self element: index of: aCollection in: aRun) celEquals: aValue in: aRun) ifTrue: [ ^ true ] ].
	^ false
]

{ #category : 'values' }
CELLibrary >> list: aCollection includesAll: anotherCollection in: aRun [

	1 to: anotherCollection size do: [ :index |
	(self list: aCollection includes: (self element: index of: anotherCollection in: aRun) in: aRun) ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'values' }
CELLibrary >> list: aCollection includesAny: anotherCollection in: aRun [

	1 to: anotherCollection size do: [ :index |
	(self list: aCollection includes: (self element: index of: anotherCollection in: aRun) in: aRun) ifTrue: [ ^ true ] ].
	^ false
]

{ #category : 'accessing' }
CELLibrary >> macros [
	"The macros that rules can use together with my functions."

	^ #(  )
]

{ #category : 'private' }
CELLibrary >> overloadFrom: aPragma in: aMethod [

	| overload |
	(#( cel: cel:cost: cel:cost:size: celRuntime: celRuntime:cost: celLazy: ) includes: aPragma selector) ifFalse: [ ^ nil ].
	overload := CELSignatureReader
		            readFunction: aPragma arguments first
		            types: (Dictionary newFrom: (self types collect: [ :type | type name -> type ])).
	overload
		isDeclared: (aPragma selector beginsWith: 'celRuntime:') not;
		isLazy: aPragma selector = #celLazy:;
		implementation: (self implementationFor: overload in: aMethod).
	aPragma arguments size > 1 ifTrue: [ overload costRule: (self ruleNamed: aPragma arguments second) ].
	aPragma arguments size > 2 ifTrue: [ overload sizeRule: (self ruleNamed: aPragma arguments third) ].
	^ overload
]

{ #category : 'private' }
CELLibrary >> overloads [

	| overloads |
	overloads := OrderedCollection new.
	(self class withAllSuperclasses copyUpTo: CELLibrary) do: [ :class |
			class methods do: [ :method |
				method pragmas do: [ :pragma | (self overloadFrom: pragma in: method) ifNotNil: [ :overload | overloads add: overload ] ] ] ].
	^ overloads
]

{ #category : 'costs' }
CELLibrary >> pairsCost: sizes [
	"The cost of comparing each element of a list with each one of another."

	^ sizes first * sizes second + 1
]

{ #category : 'costs' }
CELLibrary >> patternCost: sizes [
	"The cost of reading a text with a regular expression, which is the second argument."

	^ sizes first + 1 * 0.025 * sizes second + sizes second
]

{ #category : 'accessing' }
CELLibrary >> prepare: anEnvironment [
	"An environment calls me when I am added to it. A library can change more there."

	
]

{ #category : 'costs' }
CELLibrary >> productOfSizes: sizes [

	^ sizes first * sizes second
]

{ #category : 'costs' }
CELLibrary >> productOfTextsCost: sizes [
	"The cost of looking for one text in another."

	^ sizes first * 0.1 * (sizes second * 0.1 max: 1)
]

{ #category : 'costs' }
CELLibrary >> regexFor: aPattern readingTimes: anInteger in: aRun [
	"Answer the CELRegex, or a failure. Spend what #patternCost: could not know: how much a pattern such as `a{1000}` grows."

	| regex |
	regex := aRun regexFor: aPattern.
	(regex isCELValue and: [ regex excessSize > 0 ]) ifTrue: [
			aRun spend: (self patternCost: {
						 anInteger.
						 regex excessSize }) ceiling ].
	^ regex
]

{ #category : 'private' }
CELLibrary >> ruleNamed: aSelector [

	^ aSelector ifNotNil: [ [ :sizes | self perform: aSelector with: sizes ] ]
]

{ #category : 'costs' }
CELLibrary >> secondSize: sizes [

	^ sizes second
]

{ #category : 'costs' }
CELLibrary >> sumOfSizes: sizes [

	^ sizes first + sizes second
]

{ #category : 'costs' }
CELLibrary >> textCost: sizes [
	"The cost of reading the first argument once, when it is a text or bytes: a tenth for each character."

	^ sizes first * 0.1
]

{ #category : 'costs' }
CELLibrary >> twicePairsCost: sizes [

	^ sizes first * sizes second * 2 + 1
]

{ #category : 'accessing' }
CELLibrary >> types [
	"The types that I add. A rule can name them."

	^ #(  )
]
