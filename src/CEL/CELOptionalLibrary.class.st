"
I give values that may be absent: `optional.of`, `optional.none`, `a.?b`, `a[?b]`, `[?a]`, `optMap` and what else belongs to them.

```smalltalk
CEL evaluate: 'user.?nickname.orValue(user.name)' with: { 'user' -> { 'name' -> 'Ada' } asDictionary } asDictionary ""'Ada'""
```

An environment that has me reads the question marks. Pharo sees an optional value as a CELOptional.
"
Class {
	#name : 'CELOptionalLibrary',
	#superclass : 'CELLibrary',
	#category : 'CEL-Library',
	#package : 'CEL',
	#tag : 'Library'
}

{ #category : 'testing' }
CELOptionalLibrary class >> isExtra [

	^ true
]

{ #category : 'functions' }
CELOptionalLibrary >> firstOf: aCollection in: aRun [

	<cel: 'list<~T>.first() -> optional_type<~T>'>
	^ self list: aCollection optionalAt: 0 in: aRun
]

{ #category : 'functions' }
CELOptionalLibrary >> hasValue: anOptional [

	<cel: 'optional_type<~T>.hasValue() -> bool'>
	^ anOptional isPresent
]

{ #category : 'functions' }
CELOptionalLibrary >> lastOf: aCollection in: aRun [

	<cel: 'list<~T>.last() -> optional_type<~T>'>
	^ self list: aCollection optionalAt: aCollection size - 1 in: aRun
]

{ #category : 'functions' }
CELOptionalLibrary >> list: aCollection optionalAt: anIndex in: aRun [

	<cel: '_[?_](list<~T>, int) -> optional_type<~T>'>
	<celRuntime: '_[?_](list<~T>, uint) -> optional_type<~T>'>
	<celRuntime: '_[?_](list<~T>, double) -> optional_type<~T>'>
	| index |
	index := anIndex celKey.
	index isInteger ifFalse: [ ^ self invalid: 'The index of a list must be a whole number' ].
	^ (index between: 0 and: aCollection size - 1)
		  ifTrue: [ self present: (aCollection celElementAt: index + 1 in: aRun) ]
		  ifFalse: [ CELOptional none ]
]

{ #category : 'accessing' }
CELOptionalLibrary >> macroNamed: aName isFlat: aBoolean [

	^ CELMacro member: aName arguments: 2 expansion: [ :call |
			  (call newNode: CELOptionalMapNode)
				  target: call target;
				  name: (call variable: 1);
				  body: (call argument: 2);
				  isFlat: aBoolean;
				  yourself ]
]

{ #category : 'accessing' }
CELOptionalLibrary >> macros [

	^ {
		  (self macroNamed: 'optMap' isFlat: false).
		  (self macroNamed: 'optFlatMap' isFlat: true) }
]

{ #category : 'functions' }
CELOptionalLibrary >> map: aMap optionalAt: aKey in: aRun [

	<cel: '_[?_](map<~K, ~V>, ~K) -> optional_type<~V>' cost: nil size: nil spends: #secondKeyCost:>
	^ self present: (CELStandardLibrary default
			   map: aMap
			   at: aKey
			   in: aRun
			   ifAbsent: [ ^ CELOptional none ])
]

{ #category : 'functions' }
CELOptionalLibrary >> none [

	<cel: 'optional.none() -> optional_type<~T>'>
	^ CELOptional none
]

{ #category : 'functions' }
CELOptionalLibrary >> optional: anOptional at: anIndex in: aRun [

	<cel: '_[_](optional_type<list<~T>>, int) -> optional_type<~T>'>
	<cel: '_[?_](optional_type<list<~T>>, int) -> optional_type<~T>'>
	<cel: '_[_](optional_type<map<~K, ~V>>, ~K) -> optional_type<~V>' cost: nil size: nil spends: #secondKeyCost:>
	<cel: '_[?_](optional_type<map<~K, ~V>>, ~K) -> optional_type<~V>' cost: nil size: nil spends: #secondKeyCost:>
	| value |
	value := anOptional valueIfNone: [ ^ anOptional ].
	value celType == CELType map ifTrue: [ ^ self map: value optionalAt: anIndex in: aRun ].
	value celType == CELType list ifTrue: [ ^ self list: value optionalAt: anIndex in: aRun ].
	^ CELFailure noOverloadOf: '_[?_]' for: {
			  value celType.
			  anIndex celType }
]

{ #category : 'functions' }
CELOptionalLibrary >> optional: anOptional hasValue: aValue in: aRun [

	<cel: 'optional_type<~T>.hasValue(~T) -> bool' cost: nil size: nil spends: #smallerEqualityCost:>
	^ anOptional ifPresent: [ :value | value celEquals: aValue in: aRun ] ifNone: [ false ]
]

{ #category : 'functions' }
CELOptionalLibrary >> optional: anOptional or: aBlock [

	<celLazy: 'optional_type<~T>.or(optional_type<~T>) -> optional_type<~T>'>
	| other |
	anOptional isPresent ifTrue: [ ^ anOptional ].
	other := aBlock value.
	^ (other isCELValue not or: [ other celType == CELType optional ])
		  ifTrue: [ other ]
		  ifFalse: [
				  CELFailure noOverloadOf: 'or' for: {
						  CELType optional.
						  other celType } ]
]

{ #category : 'functions' }
CELOptionalLibrary >> optional: anOptional orValue: aBlock [

	<celLazy: 'optional_type<~T>.orValue(~T) -> ~T'>
	^ anOptional valueIfNone: aBlock
]

{ #category : 'accessing' }
CELOptionalLibrary >> prepare: anEnvironment [

	anEnvironment allowsOptionals: true.
	anEnvironment addType: CELType optional
]

{ #category : 'evaluating' }
CELOptionalLibrary >> present: aValue [
	"An error stays an error."

	^ aValue isCELValue
		  ifTrue: [ CELOptional with: aValue ]
		  ifFalse: [ aValue ]
]

{ #category : 'functions' }
CELOptionalLibrary >> unwrap: aCollection in: aRun [

	<cel: 'optional.unwrap(list<optional_type<~T>>) -> list<~T>' cost: #firstPlusOneCost: size: #firstSizeOrLess:>
	<cel: 'list<optional_type<~T>>.unwrapOpt() -> list<~T>' cost: #firstPlusOneCost: size: #firstSizeOrLess:>
	^ Array streamContents: [ :stream |
			  1 to: aCollection size do: [ :index |
					  | element |
					  element := self element: index of: aCollection in: aRun.
					  element celType == CELType optional ifFalse: [ ^ CELFailure noOverloadOf: 'unwrap' for: { element celType } ].
					  element ifPresent: [ :value | stream nextPut: value ] ifNone: [ ] ] ]
]

{ #category : 'functions' }
CELOptionalLibrary >> valueOf: anOptional [

	<cel: 'optional_type<~T>.value() -> ~T'>
	^ anOptional valueIfNone: [ self invalid: 'There is no value in optional.none()' ]
]

{ #category : 'functions' }
CELOptionalLibrary >> with: aValue [

	<cel: 'optional.of(~T) -> optional_type<~T>'>
	^ CELOptional with: aValue
]

{ #category : 'functions' }
CELOptionalLibrary >> withNonZero: aValue in: aRun [

	<cel: 'optional.ofNonZeroValue(~T) -> optional_type<~T>'>
	^ (aValue celIsZeroIn: aRun)
		  ifTrue: [ CELOptional none ]
		  ifFalse: [ CELOptional with: aValue ]
]
