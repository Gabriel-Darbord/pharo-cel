"
I am one evaluation of a rule. I have the values of its variables, and I count what the rule spends. When it spends more than my limit, I signal a CELLimitExceeded.

```smalltalk
run := CELRun of: CELEnvironment new bindings: Dictionary new limit: 100.
run spend: 3.
run spent ""3""
```
"
Class {
	#name : 'CELRun',
	#superclass : 'Object',
	#instVars : [
		'environment',
		'bindings',
		'globals',
		'locals',
		'spent',
		'limit',
		'regexes'
	],
	#category : 'CEL-Evaluation',
	#package : 'CEL',
	#tag : 'Evaluation'
}

{ #category : 'instance creation' }
CELRun class >> of: anEnvironment bindings: aDictionary limit: anInteger [

	^ self new setEnvironment: anEnvironment bindings: aDictionary limit: anInteger
]

{ #category : 'variables' }
CELRun >> binds: aName [

	^ bindings includesKey: aName
]

{ #category : 'accessing' }
CELRun >> environment [

	^ environment
]

{ #category : 'variables' }
CELRun >> globalAt: anInteger for: aVariable [

	| value |
	value := globals at: anInteger.
	value == self ifTrue: [
			value := self valueOf: aVariable.
			globals at: anInteger put: value ].
	^ value
]

{ #category : 'initialization' }
CELRun >> globals: aSize locals: anotherSize regexes: aCache [
	"A variable that was not read yet is marked with myself, because nil is a value."

	globals := Array new: aSize withAll: self.
	locals := Array new: anotherSize.
	regexes := aCache
]

{ #category : 'variables' }
CELRun >> localAt: anInteger [

	^ locals at: anInteger
]

{ #category : 'variables' }
CELRun >> localAt: anInteger put: aValue [

	^ locals at: anInteger put: aValue
]

{ #category : 'converting' }
CELRun >> messageFor: aRecord [
	"Answer the message for a CELRecord, or a CELFailure. Only the environment says what the name of its type means."

	^ (environment messageTypeNamed: aRecord typeName)
		  ifNil: [ CELFailure unknownType: aRecord typeName ]
		  ifNotNil: [ :type | type messageFor: aRecord in: self ]
]

{ #category : 'accessing' }
CELRun >> regexFor: aString [
	"Answer a CELRegex or a failure."

	^ [ regexes regexFor: aString ]
		  on: CELRegexError
		  do: [ :error |
		  CELFailure kind: #invalidArgument message: ('The regular expression is wrong: {1}' format: { error messageText }) ]
]

{ #category : 'evaluating' }
CELRun >> require: aValue [
	"An operation that looks into a value cannot answer an error of a part of it, so the whole rule ends with this error."

	aValue isCELValue ifFalse: [
			CELInterruption new
				result: aValue;
				signal ].
	^ aValue
]

{ #category : 'initialization' }
CELRun >> setEnvironment: anEnvironment bindings: aDictionary limit: anInteger [

	environment := anEnvironment.
	bindings := aDictionary.
	limit := anInteger.
	spent := 0
]

{ #category : 'evaluating' }
CELRun >> spend: anInteger [
	"An operation calls me before it begins, so that one operation alone cannot take too long."

	(spent := spent + anInteger) > limit ifTrue: [
			CELLimitExceeded new
				limit: limit;
				result: (CELFailure kind: #limitExceeded message: ('The rule costs more than {1}' format: { limit }));
				signal ]
]

{ #category : 'accessing' }
CELRun >> spent [

	^ spent
]

{ #category : 'converting' }
CELRun >> standInFor: anObject [
	"Answer what a rule gets in the place of an object of the program."

	^ (environment objectTypeOf: anObject) standInFor: anObject
]

{ #category : 'variables' }
CELRun >> valueOf: aVariable [
	"The program gives the value once, so the rule does not pay for what is converted in it. An error in it can end the rule, and then too the rule has cost what it paid."

	| value paid |
	value := bindings
		         at: aVariable name
		         ifAbsent: [
		         ^ CELFailure kind: #unboundVariable message: ('The variable "{1}" has no value' format: { aVariable name }) ].
	paid := spent.
	spent := Float negativeInfinity.
	^ [ aVariable type valueOf: value named: aVariable name in: self ] ensure: [ spent := paid ]
]
