"
I say whether a value of one type can stand where another type is expected, and which type two values have in common. On the way I bind the variables in the types.

```smalltalk
| matcher elements |
matcher := CELTypeMatcher new.
elements := matcher newVariable.
matcher is: (CELType listOf: CELType int) assignableTo: (CELType listOf: elements). ""true""
matcher resolve: elements. ""int""
```

A text can make types that are very large, and that share their parts. So I count what I do, and give up at a limit.
"
Class {
	#name : 'CELTypeMatcher',
	#superclass : 'Object',
	#instVars : [
		'trail',
		'variableCount',
		'steps',
		'whenTooLarge'
	],
	#category : 'CEL-Checking',
	#package : 'CEL',
	#tag : 'Checking'
}

{ #category : 'accessing' }
CELTypeMatcher class >> maximumSize [
	"How many names one type can have in it."

	^ 1000
]

{ #category : 'accessing' }
CELTypeMatcher class >> maximumSteps [

	^ 1000000
]

{ #category : 'variables' }
CELTypeMatcher >> attempt: aBlock [
	"Answer whether the block answers true. Forget what it learned if not."

	| mark |
	mark := trail size.
	aBlock value ifTrue: [ ^ true ].
	self undoTo: mark.
	^ false
]

{ #category : 'variables' }
CELTypeMatcher >> bind: aVariable to: aType [

	trail add: aVariable -> aVariable binding.
	aVariable binding: aType
]

{ #category : 'limits' }
CELTypeMatcher >> checked: aType [
	"Answer the type if it is not too large."

	aType size > self class maximumSize ifTrue: whenTooLarge.
	^ aType
]

{ #category : 'joining' }
CELTypeMatcher >> commonTypeOf: aType and: anotherType [
	"Answer the type for a value that is of one of two types that go together."

	^ self join: (self resolve: aType) with: (self resolve: anotherType)
]

{ #category : 'limits' }
CELTypeMatcher >> countStep [

	steps := steps + 1.
	steps > self class maximumSteps ifTrue: whenTooLarge
]

{ #category : 'resolving' }
CELTypeMatcher >> final: aType [
	"Answer the type without variables. What nobody knows is `dyn`."

	^ self resolve: aType default: CELType dyn
]

{ #category : 'matching' }
CELTypeMatcher >> generalize: aType [
	"The argument is `dyn`, so it says nothing about the type parameters of the function."

	aType hasTypeParameters ifFalse: [ ^ self ].
	(aType isTypeVariable and: [ aType isOfCall and: [ (self resolve: aType) isDyn not ] ]) ifTrue: [
		self bind: aType to: CELType dyn ].
	aType parameters do: [ :each | self generalize: each ]
]

{ #category : 'testing' }
CELTypeMatcher >> hasVariableOfCall: aType [

	aType hasTypeParameters ifFalse: [ ^ false ].
	^ (aType isTypeVariable and: [ aType isOfCall ]) or: [ aType parameters anySatisfy: [ :each | self hasVariableOfCall: each ] ]
]

{ #category : 'initialization' }
CELTypeMatcher >> initialize [

	super initialize.
	trail := OrderedCollection new.
	variableCount := 0.
	steps := 0.
	whenTooLarge := [ CELLimitExceeded signal: 'The types are too large' ]
]

{ #category : 'matching' }
CELTypeMatcher >> is: aType assignableTo: aTarget [
	"Whether a value of the first type can stand where the second one is expected. If so, the variables in them know more afterwards."

	^ self attempt: [ self match: aType to: aTarget ]
]

{ #category : 'testing' }
CELTypeMatcher >> is: aVariable in: aType [

	self countStep.
	aType == aVariable ifTrue: [ ^ true ].
	aType hasTypeParameters ifFalse: [ ^ false ].
	aType isTypeVariable ifTrue: [ ^ aType binding isNotNil and: [ self is: aVariable in: aType binding ] ].
	^ aType parameters anySatisfy: [ :each | self is: aVariable in: each ]
]

{ #category : 'joining' }
CELTypeMatcher >> join: aType with: anotherType [

	self countStep.
	aType = anotherType ifTrue: [ ^ aType ].
	(aType isDyn or: [ anotherType isDyn ]) ifTrue: [ ^ CELType dyn ].
	(aType isTypeVariable or: [ aType isNull ]) ifTrue: [ ^ anotherType ].
	(anotherType isTypeVariable or: [ anotherType isNull ]) ifTrue: [ ^ aType ].
	(aType isType and: [ anotherType isType ]) ifTrue: [ ^ CELType type ].
	aType isWrapper ifTrue: [ ^ aType ].
	aType parameters ifNotEmpty: [
		^ aType withParameters: (aType parameters with: anotherType parameters collect: [ :each :other | self join: each with: other ]) ].
	^ (aType accepts: anotherType)
		  ifTrue: [ aType ]
		  ifFalse: [ anotherType ]
]

{ #category : 'matching' }
CELTypeMatcher >> match: aType to: aTarget [

	self countStep.
	aType == aTarget ifTrue: [ ^ true ].
	aTarget isTypeVariable ifTrue: [ ^ self match: aType withVariable: aTarget ].
	aType isTypeVariable ifTrue: [ ^ self match: aTarget withVariable: aType ].
	aType isDyn ifTrue: [
			self generalize: aTarget.
			^ true ].
	aTarget isDyn ifTrue: [ ^ true ].
	aType isNull ifTrue: [ ^ aTarget isNullable ].
	aTarget isNull ifTrue: [ ^ aType isNullable ].
	(aType isType and: [ aTarget isType ]) ifTrue: [ ^ self matchTypeOfType: aType to: aTarget ].
	aType parameters size = aTarget parameters size ifFalse: [ ^ false ].
	(aTarget unwrapped accepts: aType unwrapped) ifFalse: [ ^ false ].
	aType parameters with: aTarget parameters do: [ :each :target | (self match: each to: target) ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'matching' }
CELTypeMatcher >> match: aType withVariable: aVariable [

	| type old |
	type := aType.
	[ type isTypeVariable and: [ type binding isNotNil ] ] whileTrue: [
			type == aVariable ifTrue: [ ^ true ].
			type := type binding ].
	type == aVariable ifTrue: [ ^ true ].
	old := aVariable binding.
	old ifNil: [
			(self is: aVariable in: type) ifTrue: [ ^ false ].
			self bind: aVariable to: aType.
			^ true ].
	((self is: type assignableTo: old) or: [ self is: old assignableTo: type ]) ifFalse: [ ^ false ].
	(type isDyn and: [ aVariable isOfCall not ]) ifFalse: [ self widen: aVariable with: type ].
	^ true
]

{ #category : 'matching' }
CELTypeMatcher >> matchTypeOfType: aType to: aTarget [
	"One type is as good as another one, as in `type(1) == string`. But a function can ask for the type of a list."

	(aType parameters isEmpty or: [ aTarget parameters isEmpty ]) ifTrue: [ ^ true ].
	^ (self hasVariableOfCall: aTarget) not or: [ self match: aType first to: aTarget first ]
]

{ #category : 'variables' }
CELTypeMatcher >> newVariable [
	"Answer the type of a value of which nothing is known yet."

	^ self newVariableOfCall
		  isOfCall: false;
		  yourself
]

{ #category : 'variables' }
CELTypeMatcher >> newVariableOfCall [
	"Answer a variable for a type parameter of a function."

	variableCount := variableCount + 1.
	^ (CELTypeVariable named: variableCount printString)
		  isOfCall: true;
		  yourself
]

{ #category : 'resolving' }
CELTypeMatcher >> resolve: aType [
	"Answer the type with everything that is known of its variables. The others stay."

	^ self resolve: aType default: nil
]

{ #category : 'resolving' }
CELTypeMatcher >> resolve: aType default: aDefault [

	| types |
	aType hasTypeParameters ifFalse: [ ^ aType ].
	self countStep.
	aType isTypeVariable ifTrue: [
			aType binding ifNil: [ ^ aDefault ifNil: [ aType ] ].
			^ self resolve: aType binding default: aDefault ].
	types := aType parameters collect: [ :each | self resolve: each default: aDefault ].
	aType isType ifTrue: [ ^ CELType typeOf: types first ].
	^ self checked: (aType withParameters: types)
]

{ #category : 'resolving' }
CELTypeMatcher >> resolve: aType parameters: aDictionary [
	"Answer the type of a declaration with my variables in the place of its type parameters."

	aType hasTypeParameters ifFalse: [ ^ aType ].
	aType isTypeParameter ifTrue: [ ^ aDictionary at: aType name ifAbsentPut: [ self newVariableOfCall ] ].
	^ aType withParameters: (aType parameters collect: [ :each | self resolve: each parameters: aDictionary ])
]

{ #category : 'variables' }
CELTypeMatcher >> undoTo: anInteger [

	[ trail size > anInteger ] whileTrue: [
			| last |
			last := trail removeLast.
			last key binding: last value ]
]

{ #category : 'accessing' }
CELTypeMatcher >> whenTooLarge: aBlock [
	"The block signals the error."

	whenTooLarge := aBlock
]

{ #category : 'matching' }
CELTypeMatcher >> widen: aVariable with: aType [

	| old new |
	old := self resolve: aVariable binding.
	new := self commonTypeOf: old and: aType.
	(new = old or: [ self is: aVariable in: new ]) ifFalse: [ self bind: aVariable to: new ]
]

{ #category : 'variables' }
CELTypeMatcher >> withoutLearning: aBlock [
	"Answer the value of the block. Forget what it learned."

	| mark |
	mark := trail size.
	^ [ aBlock value ] ensure: [ self undoTo: mark ]
]
