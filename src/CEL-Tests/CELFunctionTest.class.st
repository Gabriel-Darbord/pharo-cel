"
I test the functions that a program adds in Pharo.

```smalltalk
CELFunctionTest suite run
```
"
Class {
	#name : 'CELFunctionTest',
	#superclass : 'TestCase',
	#instVars : [
		'environment'
	],
	#category : 'CEL-Tests-Tests',
	#package : 'CEL-Tests',
	#tag : 'Tests'
}

{ #category : 'running' }
CELFunctionTest >> setUp [

	super setUp.
	environment := CELEnvironment new
]

{ #category : 'tests' }
CELFunctionTest >> testArgumentsAreObjectsOfPharo [

	| seen |
	environment function: 'see(dyn) -> bool' do: [ :value |
			seen := value.
			true ].
	{
		('3u' -> 3).
		('[1u, ["a"]]' -> #( 1 #( 'a' ) )).
		('{"a": 1u}' -> (Dictionary newFromPairs: { 'a'. 1 })).
		('null' -> nil).
		('duration("1m")' -> 1 minute) } do: [ :each |
			self assert: (self valueOf: 'see(' , each key , ')') equals: true.
			self assert: seen equals: each value ]
]

{ #category : 'tests' }
CELFunctionTest >> testErrorOfAFunction [
	"The rule stops with an error. Its text shows nothing of what happened inside of the program."

	| failure |
	environment function: 'broken(int) -> bool' do: [ :number | Error signal: 'The password is 1234' ].
	failure := self valueOf: 'broken(1)'.
	self assert: failure kind equals: #functionError.
	self deny: (failure messageText includesSubstring: 'password').
	self assert: failure cause messageText equals: 'The password is 1234'.
	self assert: (self valueOf: 'broken(1) || true') equals: true
]

{ #category : 'tests' }
CELFunctionTest >> testErrorsAndUnknownValuesDoNotReachTheFunction [

	| calls |
	calls := 0.
	environment
		variable: 'x' type: CELType int;
		function: 'count(int) -> int' do: [ :number |
				calls := calls + 1.
				number ].
	self assert: (self valueOf: 'count(1 / 0)') kind equals: #divisionByZero.
	self assert: ((environment compile: 'count(x)') resultWith: { ('x' -> (CELUnknown named: 'x')) }) names equals: #( 'x' ).
	self assert: calls equals: 0
]

{ #category : 'tests' }
CELFunctionTest >> testFunction [

	environment function: 'twice(int) -> int' do: [ :number | number * 2 ].
	self assert: (self valueOf: 'twice(4) + 1') equals: 9.
	self assert: (environment compile: 'twice(4)') type equals: CELType int.
	self should: [ environment compile: 'twice("a")' ] raise: CELTypeError
]

{ #category : 'tests' }
CELFunctionTest >> testFunctionOfAValue [
	"The value on which the function is called comes first."

	environment function: 'string.repeated(int) -> string' do: [ :text :times | String new: times * text size withAll: text first ].
	self assert: (self valueOf: '"a".repeated(3)') equals: 'aaa'.
	self should: [ environment compile: 'repeated("a", 3)' ] raise: CELTypeError
]

{ #category : 'tests' }
CELFunctionTest >> testNameThatALibraryUses [
	"The optional library has a lazy function `or` for its own type."

	environment := CELEnvironment extended.
	environment function: 'int.or(int) -> int' do: [ :a :b | a bitOr: b ].
	self assert: (self valueOf: '5.or(2)') equals: 7.
	self assert: (self valueOf: 'optional.none().or(optional.of(3)).value()') equals: 3
]

{ #category : 'tests' }
CELFunctionTest >> testResultHasTheDeclaredType [

	environment
		function: 'one() -> uint' do: [ 1 ];
		function: 'wrong() -> int' do: [ 'one' ].
	self assert: (self valueOf: 'type(one()) == uint') equals: true.
	self assert: (self valueOf: 'wrong()') kind equals: #typeMismatch
]

{ #category : 'tests' }
CELFunctionTest >> testSameNameForOtherTypes [

	environment
		function: 'kind(int) -> string' do: [ :number | 'a number' ];
		function: 'kind(string) -> string' do: [ :text | 'a text' ];
		function: 'kind(list<~T>) -> string' do: [ :list | 'a list' ].
	self assert: (self valueOf: '[kind(1), kind("a"), kind([1])]') equals: #( 'a number' 'a text' 'a list' ).
	self assert: (self valueOf: 'kind(dyn("a"))') equals: 'a text'.
	self assert: (self valueOf: 'kind(dyn(true))') kind equals: #noSuchOverload
]

{ #category : 'tests' }
CELFunctionTest >> testSameSignatureReplacesAFunction [

	environment function: 'size(string) -> int' do: [ :text | 0 ].
	self assert: (self valueOf: '[size("abc"), size([1])]') equals: #( 0 1 )
]

{ #category : 'tests' }
CELFunctionTest >> testTypeParameters [

	environment function: 'firstOr(list<~T>, ~T) -> ~T' do: [ :list :other |
			list isEmpty
				ifTrue: [ other ]
				ifFalse: [ list first ] ].
	self assert: (environment compile: 'firstOr([1], 2)') type equals: CELType int.
	self assert: (self valueOf: 'firstOr([], 2)') equals: 2.
	self assert: (self valueOf: 'firstOr(["a"], "b")') equals: 'a'
]

{ #category : 'tests' }
CELFunctionTest >> testWrongSignatureIsRefused [

	#( 'f(int -> int' 'f(Missing) -> int' '(int) -> int' 'f(int) -> int int' '' ) do: [ :signature |
		self should: [ environment function: signature do: [ :number | 0 ] ] raise: CELSignatureError ]
]

{ #category : 'tests' }
CELFunctionTest >> valueOf: aText [

	^ (environment compile: aText) resultWith: #(  )
]
