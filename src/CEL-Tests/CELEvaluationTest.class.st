"
I test what a rule gives: values, errors and unknown values, and how the objects of a program go in and come out. The official suite tests the functions one by one: see CELConformanceTest.
"
Class {
	#name : 'CELEvaluationTest',
	#superclass : 'TestCase',
	#category : 'CEL-Tests-Evaluation',
	#package : 'CEL-Tests',
	#tag : 'Evaluation'
}

{ #category : 'private' }
CELEvaluationTest >> assert: aText failsWith: aSymbol [

	| result |
	result := self resultOf: aText with: #(  ).
	self deny: result isCELValue description: [ aText , ' gave ' , result printString ].
	self assert: result kind equals: aSymbol
]

{ #category : 'private' }
CELEvaluationTest >> assert: aText gives: anObject [

	self assert: (CEL evaluate: aText) equals: anObject
]

{ #category : 'private' }
CELEvaluationTest >> resultOf: aText with: bindings [

	| environment |
	environment := CELEnvironment new.
	bindings do: [ :each | environment variable: each key type: CELType dyn ].
	^ (environment compile: aText) resultWith: bindings
]

{ #category : 'tests - values' }
CELEvaluationTest >> testDeclaredTypesConvertAndCheck [

	| environment |
	environment := CELEnvironment new
		               variable: 'u' type: 'uint';
		               variable: 'd' type: 'double';
		               variable: 'us' type: 'list<uint>';
		               variable: 'm' type: 'map<string, double>';
		               variable: 't' type: 'timestamp';
		               variable: 'w' type: 'int_wrapper';
		               yourself.
	{
		('type(u) == uint' -> { ('u' -> 3) }).
		('type(d) == double' -> { ('d' -> 3) }).
		('type(us[1]) == uint' -> { ('us' -> #( 1 2 )) }).
		('type(m.a) == double' -> { ('m' -> (Dictionary newFromPairs: { 'a'. 1 })) }).
		('t == null' -> { ('t' -> nil) }).
		('w == null' -> { ('w' -> nil) }) } do: [ :each |
		self assert: ((environment compile: each key) resultWith: each value) equals: true ].
	{
		('u == u' -> { ('u' -> 'a') }).
		('d == d' -> { ('d' -> nil) }).
		('us == us' -> { ('us' -> #( 'a' )) }).
		('t == t' -> { ('t' -> 5) }).
		('w == 1' -> { ('w' -> 'a') }) } do: [ :each |
		self assert: ((environment compile: each key) resultWith: each value) kind equals: #typeMismatch ].
	self assert: ((environment compile: 'u == u') resultWith: { ('u' -> -1) }) kind equals: #overflow
]

{ #category : 'tests' }
CELEvaluationTest >> testDoublesTooLarge [

	self assert: 'double("1e400")' failsWith: #overflow.
	self assert: (self resultOf: 'double("-inf")' with: #(  )) equals: Float negativeInfinity
]

{ #category : 'tests - errors' }
CELEvaluationTest >> testErrorHasPosition [

	| failure |
	failure := self resultOf: '1 + 2 / (3 - 3)' with: #(  ).
	self assert: failure position equals: 7.
	self assert: failure messageText equals: 'Division by zero'
]

{ #category : 'tests - errors' }
CELEvaluationTest >> testKindsOfErrors [

	self assert: '9223372036854775807 + 1' failsWith: #overflow.
	self assert: '0u - 1u' failsWith: #overflow.
	self assert: '-(-9223372036854775807 - 1)' failsWith: #overflow.
	self assert: '1 / 0' failsWith: #divisionByZero.
	self assert: '1u % 0u' failsWith: #modulusByZero.
	self assert: '[1][1]' failsWith: #indexOutOfBounds.
	self assert: '[1][-1]' failsWith: #indexOutOfBounds.
	self assert: '{"a": 1}["b"]' failsWith: #noSuchKey.
	self assert: '{"a": 1}.b' failsWith: #noSuchKey.
	self assert: '{"a": 1, "a": 2}' failsWith: #repeatedKey.
	self assert: '{1: 1, 1u: 2}' failsWith: #repeatedKey.
	self assert: '{1.5: 1}' failsWith: #unsupportedKey.
	self assert: 'dyn(1) + dyn("a")' failsWith: #noSuchOverload.
	self assert: 'int("a")' failsWith: #invalidArgument.
	self assert: '"a".matches("(")' failsWith: #invalidArgument
]

{ #category : 'tests' }
CELEvaluationTest >> testLargestUnsignedNumbers [
	"A large Integer fits only where the type says uint."

	| environment large |
	large := (2 raisedTo: 64) - 1.
	environment := CELEnvironment new
		               variable: 'u' type: 'uint';
		               variable: 'us' type: 'list<uint>';
		               yourself.
	self assert: ((environment compile: 'u == 18446744073709551615u') valueWith: { ('u' -> large) }).
	self assert: ((environment compile: 'us[0] == 18446744073709551615u') valueWith: { ('us' -> { large }) }).
	self assert: ((environment compile: 'u') resultWith: { ('u' -> (large + 1)) }) kind equals: #overflow
]

{ #category : 'tests - errors' }
CELEvaluationTest >> testLogicGoesAroundErrors [
	"An operand that decides makes the error of the other one unimportant, on both sides."

	#( 'false && 1 / 0 > 0' '1 / 0 > 0 && false' ) do: [ :text | self assert: text gives: false ].
	#( 'true || 1 / 0 > 0' '1 / 0 > 0 || true' 'true ? true : 1 / 0 > 0' '[1, 0].exists(x, 1 / x > 0)' '[0, 1].exists(x, 1 / x > 0)' )
		do: [ :text | self assert: text gives: true ].
	self assert: '[0, 1].all(x, 1 / x > 1)' gives: false.
	#( 'true && 1 / 0 > 0' '1 / 0 > 0 || false' '1 / 0 > 0 ? 1 : 2' '[0, 1].all(x, 1 / x > 0)' '[0, 1].exists_one(x, 1 / x > 0)'
	   '[0].map(x, 1 / x)' '[0].filter(x, 1 / x > 0)' ) do: [ :text | self assert: text failsWith: #divisionByZero ]
]

{ #category : 'tests - names' }
CELEvaluationTest >> testLongestNameWins [

	| environment |
	environment := CELEnvironment new
		               container: 'org.app';
		               variable: 'a' type: CELType dyn;
		               variable: 'a.b' type: CELType int;
		               variable: 'org.a.b' type: CELType int;
		               yourself.
	self
		assert: ((environment compile: 'a.b') resultWith: {
					 ('a' -> (Dictionary newFromPairs: { 'b'. 1 })).
					 ('a.b' -> 2).
					 ('org.a.b' -> 3) })
		equals: 3.
	self
		assert: ((environment compile: '.a.b') resultWith: {
					 ('a.b' -> 2).
					 ('org.a.b' -> 3) })
		equals: 2.
	self assert: ((environment compile: '[7].all(a, a == 7)') resultWith: #(  )) equals: true
]

{ #category : 'tests - errors' }
CELEvaluationTest >> testMessageNamesTheOperatorAsItIsWritten [

	#( '1 + 1.0' '"+" cannot be applied to (int, double)' '-dyn("a")' '"-" cannot be applied to (string)'
	   '1 in 2' '"in" cannot be applied to (int, int)' '1[2]' '"[]" cannot be applied to (int, int)' ) pairsDo: [ :rule :message |
		self assert: ((CELEnvironment new compileUnchecked: rule) resultWith: {  }) messageText equals: message ]
]

{ #category : 'tests - evaluating' }
CELEvaluationTest >> testNobodyCanChangeARule [
	"The texts and the bytes of a rule are the same objects in each evaluation, so they are read-only."

	#( '"hello"' 'b"abc"' '["a", "b"][0]' '{"a": "b"}.a' 'true ? "admin" : "none"' ) do: [ :text |
			| value |
			value := (CELEnvironment new compile: text) valueWith: #(  ).
			self should: [ value at: 1 put: value last ] raise: ModificationForbidden ]
]

{ #category : 'tests - comparing' }
CELEvaluationTest >> testNumbersOfDifferentTypes [

	#( '1 == 1.0' '1u == 1' '1.0 == 1u' 'dyn(1) < 1.5' 'dyn(2u) > 1' '1 in [1.0]' '{1: "a"}[1u] == "a"' '[1] == [1.0]' '{1: 2} == {1u: 2.0}' '-0.0 == 0' )
		do: [ :text | self assert: text gives: true ].
	#( '0.0 / 0.0 == 0.0 / 0.0' '1 == "1"' '[1] == [2]' 'null == false' ) do: [ :text | self assert: text gives: false ]
]

{ #category : 'tests - values' }
CELEvaluationTest >> testNumbersOutOfRange [

	self assert: (self resultOf: 'x' with: { ('x' -> (2 raisedTo: 63)) }) kind equals: #overflow.
	self assert: (self resultOf: 'x == -9223372036854775808' with: { ('x' -> (2 raisedTo: 63) negated) }) equals: true.
	self assert: (self resultOf: '[x].size()' with: { ('x' -> { (2 raisedTo: 64) }) }) equals: 1.
	self assert: (self resultOf: 'x[0]' with: { ('x' -> { (2 raisedTo: 64) }) }) kind equals: #overflow
]

{ #category : 'tests - values' }
CELEvaluationTest >> testObjectsOfPharoAreValues [

	| bindings |
	bindings := {
		            ('list' -> #( 1 2 ) asOrderedCollection).
		            ('interval' -> (1 to: 3)).
		            ('set' -> #( 7 ) asSet).
		            ('symbol' -> #red).
		            ('character' -> $a).
		            ('fraction' -> (1 / 2)).
		            ('map' -> (Dictionary newFromPairs: { #name. 'Ada'. 3. 'three' })).
		            ('identity' -> (IdentityDictionary newFromPairs: { #name. 'Ada' })).
		            ('text' -> 'hello' asText) }.
	#( 'list == [1, 2]' 'interval.size() == 3' 'set == [7]' 'symbol == "red"' 'character == "a"' 'fraction == 0.5' 'map.name == "Ada"'
	   'map[3] == "three"' 'map[3.0] == "three"' '"name" in map' 'identity["name"] == "Ada"' 'type(symbol) == string'
	   'text.startsWith("he")' 'list.map(x, x * 2) == [2, 4]' ) do: [ :text |
		self assert: (self resultOf: text with: bindings) equals: true ]
]

{ #category : 'tests - evaluating' }
CELEvaluationTest >> testPatternOfTheProgramCanChange [
	"The rule keeps the expression for the next evaluation, but not the text of the program."

	| rule pattern |
	rule := CELEnvironment new
		        variable: 'pattern' type: 'string';
		        compile: '"abc".matches(pattern)'.
	pattern := 'abc' copy.
	self assert: (rule valueWith: { ('pattern' -> pattern) }).
	pattern at: 1 put: $x.
	self deny: (rule valueWith: { ('pattern' -> 'xbc') })
]

{ #category : 'tests - evaluating' }
CELEvaluationTest >> testProcessesShareARule [

	| rule results done |
	rule := CELEnvironment new
		        variable: 'x' type: CELType dyn;
		        compile: '[x, x].map(y, y + y)[0]'.
	results := (1 to: 20) collect: [ :index | nil ] as: Array.
	done := Semaphore new.
	1 to: 20 do: [ :index |
			[
				100 timesRepeat: [
						results at: index put: (rule valueWith: { ('x' -> (index odd
									   ifTrue: [ index ]
									   ifFalse: [ index printString ])) }).
						Processor yield ].
				done signal ] fork ].
	20 timesRepeat: [ done wait ].
	results withIndexDo: [ :result :index |
			self assert: result equals: (index odd
					 ifTrue: [ index * 2 ]
					 ifFalse: [ index printString , index printString ]) ]
]

{ #category : 'tests' }
CELEvaluationTest >> testRemainder [

	self assert: (self resultOf: '-7 % 3' with: #(  )) equals: -1.
	self assert: (self resultOf: '7 % -3' with: #(  )) equals: 1.
	self assert: '-9223372036854775808 % -1' failsWith: #overflow.
	self assert: '-9223372036854775808 / -1' failsWith: #overflow
]

{ #category : 'tests - values' }
CELEvaluationTest >> testResultsAreObjectsOfPharo [

	self assert: '1 + 2' gives: 3.
	self assert: '3u' gives: 3.
	self assert: '1.5' gives: 1.5.
	self assert: '"a" + "b"' gives: 'ab'.
	self assert: 'b"ab"' gives: #[ 97 98 ].
	self assert: 'null' gives: nil.
	self assert: '[1, 2u, ["a"]]' gives: #( 1 2 #( 'a' ) ).
	self assert: '{"a": 1u, 2: [3u]}' gives: (Dictionary newFromPairs: {
				 'a'.
				 1.
				 2.
				 #( 3 ) }).
	self assert: 'type(1u)' gives: CELType uint.
	self assert: 'duration("90s")' gives: 90 seconds.
	self assert: 'timestamp("2024-02-29T12:00:00Z")' gives: (DateAndTime fromString: '2024-02-29T12:00:00+00:00')
]

{ #category : 'tests - evaluating' }
CELEvaluationTest >> testResultsThatARuleMakesCanChange [

	| rule |
	rule := CELEnvironment new compile: '["a" + "b"]'.
	(rule valueWith: #(  )) first at: 1 put: $x.
	self assert: (rule valueWith: #(  )) equals: #( 'ab' )
]

{ #category : 'tests - values' }
CELEvaluationTest >> testUndeclaredObjectShowsNothing [
	"A rule sees that there is an object, and no more."

	| object |
	object := Object new.
	self assert: (self resultOf: 'x' with: { ('x' -> object) }) identicalTo: object.
	self assert: (self resultOf: 'x == x' with: { ('x' -> object) }) equals: true.
	#( 'x.name' 'x.class' 'has(x.name)' 'x.size()' 'x[0]' 'x + 1' 'string(x)' 'x < x' 'x.exists(y, true)' ) do: [ :text |
		self assert: (self resultOf: text with: { ('x' -> object) }) kind equals: #noSuchOverload ]
]

{ #category : 'tests - unknowns' }
CELEvaluationTest >> testUnknownInsideOfMap [

	| bindings |
	bindings := { ('m' -> (Dictionary newFromPairs: {
			              'a'.
			              1.
			              'b'.
			              (CELUnknown named: 'm.b') })) }.
	self assert: (self resultOf: 'm.a == 1' with: bindings) equals: true.
	self assert: (self resultOf: 'm.b == 1' with: bindings) names equals: #( 'm.b' ).
	self assert: (self resultOf: 'm == m' with: bindings) names equals: #( 'm.b' )
]

{ #category : 'tests - unknowns' }
CELEvaluationTest >> testUnknownValueAndError [
	"The unknown value could still decide, so it counts more in a logical operator. It cannot save a call."

	| unknown |
	unknown := { ('x' -> (CELUnknown named: 'x')) }.
	self assert: (self resultOf: 'x && 1 / 0 > 0' with: unknown) names equals: #( 'x' ).
	self assert: (self resultOf: '1 / 0 > 0 || x' with: unknown) names equals: #( 'x' ).
	self assert: (self resultOf: 'x + 1 / 0' with: unknown) kind equals: #divisionByZero
]

{ #category : 'tests' }
CELEvaluationTest >> testUnknownValueInsideOfALiteral [
	"An error counts more, wherever it is, and unknown values come together."

	| unknown |
	unknown := {
		           ('x' -> (CELUnknown named: 'x')).
		           ('y' -> (CELUnknown named: 'y')) }.
	#( '[x, 1, y]' '{x: 1, 2: y}' '[[x], [y]]' 'x + y' ) do: [ :text |
		self assert: (self resultOf: text with: unknown) names sorted equals: #( 'x' 'y' ) ].
	#( '[x, 1 / 0]' '{x: 1 / 0}' '{1: x, 1 / 0: 2}' 'x + (1 / 0)' ) do: [ :text |
		self assert: (self resultOf: text with: unknown) kind equals: #divisionByZero ]
]

{ #category : 'tests - unknowns' }
CELEvaluationTest >> testUnknownValues [

	| unknown |
	unknown := {
		           ('x' -> (CELUnknown named: 'x')).
		           ('y' -> (CELUnknown named: 'y')) }.
	self assert: (self resultOf: 'x && false' with: unknown) equals: false.
	self assert: (self resultOf: 'true || x' with: unknown) equals: true.
	self assert: (self resultOf: 'x || false' with: unknown) names equals: #( 'x' ).
	self assert: (self resultOf: 'x && y' with: unknown) names equals: #( 'x' 'y' ).
	self assert: (self resultOf: 'x + y' with: unknown) names equals: #( 'x' 'y' ).
	self assert: (self resultOf: 'x + x' with: unknown) names equals: #( 'x' ).
	self assert: (self resultOf: 'x ? 1 : 2' with: unknown) names equals: #( 'x' )
]

{ #category : 'tests - errors' }
CELEvaluationTest >> testValueSignalsErrors [

	| environment |
	environment := CELEnvironment new
		               variable: 'x' type: CELType dyn;
		               yourself.
	self
		should: [ (environment compile: '1 / x') valueWith: { ('x' -> 0) } ]
		raise: CELEvaluationError
		withExceptionDo: [ :error | self assert: error kind equals: #divisionByZero ].
	self
		should: [ (environment compile: '1 / x') valueWith: #(  ) ]
		raise: CELEvaluationError
		withExceptionDo: [ :error | self assert: error kind equals: #unboundVariable ].
	self
		should: [ (environment compile: '1 / x') valueWith: { ('x' -> (CELUnknown named: 'x')) } ]
		raise: CELUnknownError
		withExceptionDo: [ :error | self assert: error names equals: #( 'x' ) ]
]
