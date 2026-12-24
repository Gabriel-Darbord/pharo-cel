"
I test that a rule says why it gives its result, and that it tells only the parts that decided. See CELExplanation.
"
Class {
	#name : 'CELExplanationTest',
	#superclass : 'TestCase',
	#category : 'CEL-Tests-Tests',
	#package : 'CEL-Tests',
	#tag : 'Tests'
}

{ #category : 'asserting' }
CELExplanationTest >> explain: aString with: aDictionary gives: lines [

	| environment |
	environment := CELEnvironment extended.
	aDictionary associations do: [ :each | environment variable: each key type: 'dyn' ].
	self
		assert: ((environment compile: aString) explainWith: aDictionary) text
		equals: (String streamContents: [ :stream | lines do: [ :line | stream << line; lf ] ])
]

{ #category : 'tests' }
CELExplanationTest >> testAndTellsAllWhenItIsTrue [

	self explain: 'a > 1 && b > 1' with: { ('a' -> 2). ('b' -> 3) } asDictionary gives: #(
		'a > 1 && b > 1: true'
		'  a > 1: true'
		'    a: 2'
		'  b > 1: true'
		'    b: 3' )
]

{ #category : 'tests' }
CELExplanationTest >> testAndTellsTheFalseOperand [

	self explain: 'a > 1 && b > 1 && c > 1' with: { ('a' -> 2). ('b' -> 0). ('c' -> 0) } asDictionary gives: #(
		'a > 1 && b > 1 && c > 1: false'
		'  b > 1: false'
		'    b: 0' )
]

{ #category : 'tests' }
CELExplanationTest >> testConditionSaysWhichSideRan [

	self explain: 'a ? b : c' with: { ('a' -> false). ('b' -> 1). ('c' -> 2) } asDictionary gives: #(
		'a ? b : c: 2'
		'  a: false'
		'  c: 2' )
]

{ #category : 'tests' }
CELExplanationTest >> testFieldTellsWhatHasNoValue [

	self explain: 'a.b.c == 1' with: { 'a' -> { 'b' -> Dictionary new } asDictionary } asDictionary gives: #(
		'a.b.c == 1: error: There is no such key in the map'
		'  a.b.c: error: There is no such key in the map'
		'    a.b: {}' )
]

{ #category : 'tests' }
CELExplanationTest >> testLimit [

	| rule explanation |
	rule := CELEnvironment extended
		        limit: 50;
		        compile: 'lists.range(100).all(x, x < 200)'.
	explanation := rule explainWith: {  }.
	self should: [ explanation value ] raise: CELLimitExceeded.
	self assert: explanation part resultText equals: 'error: The rule costs more than 50'
]

{ #category : 'tests' }
CELExplanationTest >> testLiteralIsARule [

	self explain: 'true' with: Dictionary new gives: #( 'true: true' )
]

{ #category : 'tests' }
CELExplanationTest >> testLongLoopIsCut [

	| parts |
	parts := ((CELEnvironment extended compile: 'lists.range(100).all(x, x < 200)') explainWith: {  }) part.
	self assert: parts parts size equals: CELPart maximumParts.
	self assert: parts omittedCount equals: 101 - CELPart maximumParts
]

{ #category : 'tests' }
CELExplanationTest >> testLongValuesAreCut [

	| text |
	text := ((CELEnvironment extended compile: 'lists.range(1000) == [] || [lists.range(1000).map(x, string(x)).join()] == []') explainWith: {  }) text.
	self assert: text size < 5000
]

{ #category : 'tests' }
CELExplanationTest >> testLoopTellsTheElementThatDecided [

	self explain: 'a.all(x, x < 3)' with: { 'a' -> #( 1 2 3 4 ) } asDictionary gives: #(
		'a.all(x, x < 3): false'
		'  a: [1, 2, 3, 4]'
		'  x < 3: false'
		'    x: 3' )
]

{ #category : 'tests' }
CELExplanationTest >> testNameOfABoundValueTellsWhereItComesFrom [

	self explain: 'cel.bind(x, a + 1, x > 5)' with: { 'a' -> 1 } asDictionary gives: #(
		'cel.bind(x, a + 1, x > 5): false'
		'  x > 5: false'
		'    x: 2'
		'      a + 1: 2'
		'        a: 1' )
]

{ #category : 'tests' }
CELExplanationTest >> testObjectIsOnlyNamed [
	"The text goes to somebody who can read no more than a rule."

	| rule text |
	rule := CELEnvironment new
		        variable: 'user' type: CELPersonExample;
		        compile: '[user] == []'.
	text := (rule explainWith: { 'user' -> (CELPersonExample named: 'Ada' age: 36) }) text.
	self assert: (text includesSubstring: 'an object of type CELPersonExample').
	self deny: (text includesSubstring: 'Ada')
]

{ #category : 'tests' }
CELExplanationTest >> testOrTellsTheTrueOperand [

	self explain: '1 / a > 1 || b' with: { ('a' -> 0). ('b' -> true) } asDictionary gives: #(
		'1 / a > 1 || b: true'
		'  b: true' )
]

{ #category : 'tests' }
CELExplanationTest >> testSameResultAndCostAsWithoutExplanation [

	#( '[1, 2, 3].map(x, x * 2).exists(y, y > 4)' '{"a": 1}.a + 1' '1 / 0 > 1 || false' 'cel.bind(x, "a" + "b", x + x)'
	   'optional.of(3).optMap(x, x + 1).orValue(0)' 'has({"a": 1}.b) ? 1 : 2' ) do: [ :source |
			| rule evaluation explanation |
			rule := CELEnvironment extended compile: source.
			evaluation := rule evaluateWith: {  }.
			explanation := rule explainWith: {  }.
			self assert: explanation result printString equals: evaluation result printString.
			self assert: explanation cost equals: evaluation cost ]
]

{ #category : 'tests' }
CELExplanationTest >> testUnknownValue [

	self explain: 'a > 1' with: { 'a' -> (CELUnknown names: #( 'a' )) } asDictionary gives: #(
		'a > 1: not known, because of a'
		'  a: not known, because of a' )
]
