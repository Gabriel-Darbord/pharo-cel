"
I test that the cost that is estimated before a rule runs holds when it runs.
"
Class {
	#name : 'CELEstimateTest',
	#superclass : 'TestCase',
	#instVars : [
		'environment'
	],
	#category : 'CEL-Tests-Tests',
	#package : 'CEL-Tests',
	#tag : 'Tests'
}

{ #category : 'private' }
CELEstimateTest >> estimateOf: aString [

	^ (environment compile: aString) estimatedCost
]

{ #category : 'running' }
CELEstimateTest >> setUp [

	super setUp.
	environment := CELEnvironment extended
		               variable: 'names' type: 'list<string>';
		               variable: 'text' type: 'string';
		               variable: 'number' type: 'int';
		               variable: 'anything' type: 'dyn';
		               variable: 'scores' type: 'map<string, int>';
		               variable: 'person' type: CELPersonExample;
		               yourself
]

{ #category : 'tests' }
CELEstimateTest >> testArgumentsOfAnUnknownType [
	"The number or the text is known, but the function wants something else."

	#( 'size(lists.range(dyn("a")))' '"a".matches(dyn(1e300))' 'regex.replace("a", "b" + "", "c" + "")' ) do: [ :text |
			| rule |
			rule := CELEnvironment extended compile: text.
			self assert: rule estimatedCost largest >= (rule evaluateWith: #(  )) cost ]
]

{ #category : 'tests' }
CELEstimateTest >> testBranches [
	"Only one branch of a condition runs, and the second operand of a logical operator can be left out."

	self assert: (self estimateOf: 'number > 1 ? 1 : number + number + number') equals: (CELRange from: 2 to: 7).
	self assert: (self estimateOf: 'number > 1 && number > 2') equals: (CELRange from: 2 to: 4)
]

{ #category : 'tests' }
CELEstimateTest >> testBytesBecomeFewerCharacters [

	| rule |
	rule := CELEnvironment new compile: 'string(b"\xc3\xa9\xc3\xa9") + "ab" == ""'.
	self assert: rule estimatedCost smallest <= (rule evaluateWith: #(  )) cost
]

{ #category : 'tests' }
CELEstimateTest >> testCostError [

	environment estimateLimit: 5.
	self
		should: [ environment compile: 'lists.range(10) == [1]' ]
		raise: CELCostError
		whoseDescriptionIncludes: 'and the limit is 5'
		description: 'The message names the limit'.
	self
		should: [ environment compile: 'names == [""]' ]
		raise: CELCostError
		whoseDescriptionIncludes: 'The rule can cost'
		description: 'The message names the cost'
]

{ #category : 'tests' }
CELEstimateTest >> testCostOfEachPart [

	| rule |
	rule := environment compile: 'number > 1 && names.size() < 3'.
	self assert: (rule estimator costOf: rule node operands first) equals: (CELRange exactly: 2).
	self assert: (rule estimator costOf: rule node) equals: (CELRange from: 2 to: 5)
]

{ #category : 'tests' }
CELEstimateTest >> testEstimateLimit [

	environment estimateLimit: 100.
	self assert: (environment compile: 'number > 3') type equals: CELType bool.
	self should: [ environment compile: 'names.size() > 3 && names.all(n, n.size() < 10)' ] raise: CELCostError.
	environment sizeOf: 'names' atMost: 10.
	self assert: (environment compile: 'names.size() > 3 && names.all(n, n.size() < 10)') type equals: CELType bool
]

{ #category : 'tests' }
CELEstimateTest >> testFunctionOfTheProgram [
	"What a function costs and how large its result is, only the program knows."

	environment
		sizeOf: 'text' atMost: 100;
		function: 'string.shout() -> string' do: [ :string | string asUppercase , '!' ];
		function: 'string.twice() -> string' cost: [ :sizes | sizes first * 2 ] size: [ :sizes | sizes first * 2 ] do: [ :string | string , string ].
	self deny: (self estimateOf: 'text.shout().contains("A")') isLimited.
	self assert: (self estimateOf: 'text.twice().contains("A")') isLimited.
	self assert: (self estimateOf: 'text.twice() != ""') largest >= 200
]

{ #category : 'tests' }
CELEstimateTest >> testOfficialSuite [
	"No test of the suite costs more than was estimated for it."

	| suite |
	self timeLimit: 2 minutes.
	suite := CELConformanceSuite new.
	suite fileNames do: [ :name |
			(suite casesOf: name) do: [ :case |
					(suite isException: case) ifFalse: [ case estimateProblem ifNotNil: [ :problem | self fail: case path , ' ' , problem ] ] ] ]
]

{ #category : 'tests' }
CELEstimateTest >> testPromiseOfASize [

	| estimate |
	environment
		sizeOf: 'names' atMost: 10;
		sizeOf: 'names.@items' atMost: 20.
	estimate := self estimateOf: 'names.all(n, n != "")'.
	self assert: estimate isLimited.
	self assert: estimate largest < 100.
	self assert: (self estimateOf: 'names.all(a, names.all(b, a != b))') largest > (estimate largest * 5)
]

{ #category : 'tests' }
CELEstimateTest >> testPromiseOfTheSizeOfAField [

	self deny: (self estimateOf: 'person.roles.exists(r, r == "editor")') isLimited.
	environment
		sizeOf: 'person.roles' atMost: 10;
		sizeOf: 'person.roles.@items' atMost: 30.
	self assert: (self estimateOf: 'person.roles.exists(r, r == "editor")') isLimited.
	self deny: (self estimateOf: 'person.manager.roles.exists(r, r == "editor")') isLimited
]

{ #category : 'tests' }
CELEstimateTest >> testPromiseOfTheSizeOfAMap [

	environment
		sizeOf: 'scores' atMost: 10;
		sizeOf: 'scores.@keys' atMost: 5;
		sizeOf: 'anything' atMost: 3;
		sizeOf: 'anything.@values' atMost: 4;
		sizeOf: 'anything.@keys' atMost: 4.
	self assert: (self estimateOf: 'scores.all(k, scores[k] > 3)') isLimited.
	self assert: (self estimateOf: 'anything.all(k, anything[k].size() > 3)') isLimited
]

{ #category : 'tests' }
CELEstimateTest >> testUncheckedRule [

	self assert: (environment compileUnchecked: '1 + 2') estimatedCost equals: CELRange any
]

{ #category : 'tests' }
CELEstimateTest >> testWithoutPromiseAnythingIsPossible [

	self deny: (self estimateOf: 'names.all(n, n != "")') isLimited.
	self deny: (self estimateOf: 'text.contains("a")') isLimited.
	self assert: (self estimateOf: 'number + 1 > 3') equals: (CELRange exactly: 3)
]
