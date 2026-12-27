"
I test that no rule can take more time or memory than its environment allows. My method #expensiveRules has rules that are written to do so.
"
Class {
	#name : 'CELLimitTest',
	#superclass : 'TestCase',
	#instVars : [
		'environment'
	],
	#category : 'CEL-Tests-Tests',
	#package : 'CEL-Tests',
	#tag : 'Tests'
}

{ #category : 'accessing' }
CELLimitTest >> defaultTimeLimit [
	"There are many expensive rules, and the machine can be busy. The tests look at the time of each rule."

	^ 2 minutes
]

{ #category : 'examples' }
CELLimitTest >> expensiveRules [
	"Rules made to take as much time or memory as possible. Each one is an association of what it tries and its text."

	| nest doubled |
	nest := [ :count :before :middle :after |
	        (String new: count * before size streamContents: [ :stream | count timesRepeat: [ stream << before ] ]) , middle
	        , (String streamContents: [ :stream | count timesRepeat: [ stream << after ] ]) ].
	doubled := [ :first :next :count :last |
	           String streamContents: [ :stream |
			           stream << 'cel.bind(v0, ' << first << ', '.
			           1 to: count do: [ :index |
				           stream << 'cel.bind(v' << index printString << ', ' << (next copyReplaceAll: 'v' with: 'v' , (index - 1) printString) << ', ' ].
			           stream << (last copyReplaceAll: 'v' with: 'v' , count printString).
			           stream next: count + 1 put: $) ] ].
	^ {
		  ('four loops in each other' -> 'lists.range(1000).all(a, lists.range(1000).all(b, lists.range(1000).all(c, lists.range(1000).all(d, true))))').
		  ('a list for each element of a list' -> 'lists.range(5000).map(a, lists.range(5000)).size()').
		  ('the longest list' -> 'lists.range(9223372036854775807).size()').
		  ('lists that become flat' -> 'lists.range(3000).map(a, lists.range(3000)).flatten().size()').
		  ('a text that doubles' -> (doubled value: '"xxxxxxxx"' value: 'v + v' value: 60 value: 'v.size()')).
		  ('bytes that double' -> (doubled value: 'b"xxxxxxxx"' value: 'v + v' value: 60 value: 'v.size()')).
		  ('a list that doubles' -> (doubled value: '[1, 2]' value: 'v + v' value: 60 value: 'v.size()')).
		  ('a list with itself twice inside, handed over' -> (doubled value: '[1, 2]' value: '[v, v]' value: 60 value: 'v')).
		  ('a list with itself twice inside, compared' -> (doubled value: '[1, 2]' value: '[v, v]' value: 60 value: 'v == [v, v][0]')).
		  ('a list with itself twice inside, written' -> (doubled value: '[1, 2]' value: '[v, v]' value: 60 value: '"%s".format([v])')).
		  ('a list with itself twice inside, made flat' -> (doubled value: '[dyn(1), 2]' value: '[dyn(v), v]' value: 60 value: 'v.flatten(100).size()')).
		  ('a map with itself twice inside, compared' -> (doubled value: '{"a": dyn(1)}' value: '{"a": dyn(v), "b": v}' value: 60 value: 'v == dyn({"a": v.a, "b": v.b})')).
		  ('a text that grows as it is replaced' -> (doubled value: '"aaaaaaaa"' value: 'v.replace("a", "aaaaaaaa")' value: 20 value: 'v.size()')).
		  ('a text that grows between all characters' -> (doubled value: '"aaaaaaaa"' value: 'v.replace("", v)' value: 20 value: 'v.size()')).
		  ('a text that joins itself' -> (doubled value: '"aaaaaaaa"' value: '[v, v, v].join(v)' value: 30 value: 'v.size()')).
		  ('a text that is quoted again and again' -> (doubled value: '"\\\\\\\\"' value: 'strings.quote(v)' value: 60 value: 'v.size()')).
		  ('a text that doubles in a replacement' -> (doubled value: '"aaaaaaaa"' value: 'regex.replace(v, "^.*$", "\\0\\0")' value: 40 value: 'v.size()')).
		  ('a text that formats itself' -> (doubled value: '"aaaaaaaa"' value: '"%s%s%s".format([v, v, v])' value: 40 value: 'v.size()')).
		  ('a pattern for a slow regular expression' -> (doubled value: '"aaaaaaaa"' value: 'v + v' value: 13 value: 'v.matches("^(a+)+$") && (v + "b").matches("^(a|a)*$")')).
		  ('a pattern with large repetitions' -> '"a".matches("((((a{1000}){1000}){1000}){1000}){1000}")').
		  ('the largest pattern that is allowed' -> (doubled value: '"aaaaaaaa"' value: 'v + v' value: 13 value: 'v.matches("((a?){40}){60}b")')).
		  ('many different patterns' -> 'lists.range(100000).all(a, "a".matches("(a?){900}b" + string(a)) || true)').
		  ('a pattern in many groups' -> ('"a".matches("' , (nest value: 5000 value: '(' value: 'a' value: ')') , '")')).
		  ('searches that read the rest each time' -> (doubled value: '"aaaaaaaa"' value: 'v + v' value: 13 value: 'regex.extractAll(v, "a(.*b)?").size()')).
		  ('a search in a text that nearly has it everywhere' -> (doubled value: '"aaaaaaaa"' value: 'v + v' value: 14 value: 'v.contains(v.substring(1) + "b")')).
		  ('sorting inside of a loop' -> 'lists.range(1000).all(a, lists.range(1000).reverse().sort().size() > 0)').
		  ('comparing all pairs' -> 'lists.range(10000).distinct().size()').
		  ('comparing two long lists' -> 'sets.equivalent(lists.range(10000), lists.range(10000))').
		  ('maps in a loop' -> 'lists.range(1000).all(a, lists.range(1000).transformMap(k, v, v).size() > 0)').
		  ('long texts as keys' -> (doubled value: '"aaaaaaaa"' value: 'v + v' value: 13 value: 'lists.range(100000).all(a, {v: a}[v] == a)')).
		  ('keys with the same hash, handed over' -> 'cel.bind(m, lists.range(13000).transformMapEntry(i, v, {v * 268435456: v}), lists.range(35).map(x, m))').
		  ('long texts as keys, handed over' -> (doubled value: '"aaaaaaaa"' value: 'v + v' value: 13 value: 'lists.range(100000).map(a, {v: a})')).
		  ('a loop over many numbers' -> ('lists.range(100000).all(a, [' , (',' join: (Array new: 40000 withAll: '1')) , '] != [])')).
		  ('numbers with many digits' -> 'lists.range(100000).all(a, "%.100f".format([1.0e308]).size() > 0)').
		  ('numbers with too many digits' -> '"%.1000000000f".format([1.0])').
		  ('the smallest doubles' -> 'lists.range(300000).all(a, string(4.9e-324) != "")').
		  ('time zones' -> 'lists.range(300000).all(a, timestamp(a).getHours("America/New_York") >= 0)').
		  ('a time zone that does not exist' -> ('lists.range(300000).all(a, timestamp(0).getHours("' , ('/' join: (Array new: 32 withAll: 'a')) , '") >= 0 || true)')).
		  ('a time zone with a long name' -> (doubled value: '"::::::::"' value: 'v + v' value: 13 value: 'lists.range(300000).all(a, timestamp(0).getHours(v) >= 0 || true)')).
		  ('a pattern that is found at each character' -> (doubled value: '"aaaaaaaa"' value: 'v + v' value: 11 value: 'lists.range(1000).all(a, regex.extractAll(v, r"\ba|a").size() > 0)')).
		  ('different patterns with thousands of empty parts' -> (doubled value: '"(?:)(?:)"' value: 'v + v' value: 11 value: 'lists.range(1000).all(a, "".matches("(?:(?:a" + v + "){90}){90}" + string(a)) || true)')).
		  ('different patterns with a star after each letter' -> ('lists.range(100000).all(a, "a".matches("(?i)' , ('' join: (Array new: 300 withAll: 'a*')) , 'z" + string(a)) || true)')).
		  ('a pattern with thousands of groups' -> ('lists.range(100000).all(a, regex.replace("aaaaaaaaaa", "' , ('' join: (Array new: 4900 withAll: '()')) , '", "") == "" || true)')).
		  ('a large set that is asked for each letter again and again' -> ('lists.range(100000).all(a, "' , ((16r3041 to: 16r3090) collect: [ :code | Character value: code ] as: String) , '".matches("(?i)[^' , ((16r4E00 to: 16r51FF) collect: [ :code | Character value: code ] as: String) , ']{0,900}z") || true)')).
		  ('places between words, thousands of times' -> (doubled value: '"aaaaaaaa"' value: 'v + v' value: 5 value: 'lists.range(100000).all(a, regex.replace(v, r"(?:\B){900}z", "") == "" || true)')).
		  ('different patterns that are too large' -> 'lists.range(100000).all(a, "".matches("((a{100}){100}){10}" + string(a)) || true)').
		  ('brackets in each other' -> (nest value: 10000 value: '(' value: '1' value: ')')).
		  ('lists in each other' -> (nest value: 10000 value: '[' value: '1' value: ']')).
		  ('signs in front of each other' -> (nest value: 10000 value: '!' value: 'true' value: '')).
		  ('fields of fields' -> (nest value: 1 value: '{}' value: (nest value: 10000 value: '.a' value: '' value: '') value: '')).
		  ('conditions in each other' -> (nest value: 5000 value: 'true ? 1 : ' value: '1' value: '')).
		  ('macros in each other' -> (nest value: 200 value: '[1, 2].all(a, ' value: 'true' value: ')')).
		  ('a long text' -> (nest value: 1 value: '"' value: (String new: 1000000 withAll: $a) value: '"')).
		  ('a long sum' -> (nest value: 30000 value: '1+' value: '1' value: '')) }
]

{ #category : 'private' }
CELLimitTest >> isStopped: aRule [

	| result |
	result := aRule resultWith: #(  ).
	^ result isCELValue not and: [ result kind = #limitExceeded ]
]

{ #category : 'examples' }
CELLimitTest >> largeRules [
	"Rules nearly as long as the parser allows, made to take as much time as possible to compile. Each one is an association of what it tries and its text."

	| repeat |
	repeat := [ :text :count | ',' join: (Array new: count withAll: text) ].
	^ {
		  ('a block with many slots' -> ('cel.block([' , (repeat value: '1' value: 40000) , '], cel.index(0))')).
		  ('a block with many lists' -> ('cel.block([' , (repeat value: '[1]' value: 20000) , '], cel.index(0))')).
		  ('fields of fields' -> ('[' , (repeat value: 'd' , ('' join: (Array new: 245 withAll: '.a')) value: 200) , ']')).
		  ('optional elements' -> ('[' , (repeat value: '?optional.none()' value: 5800) , ']')).
		  ('empty lists' -> ('[' , (repeat value: '[]' value: 33000) , ']')).
		  ('calls' -> ('[' , (repeat value: '[]+[]' value: 16000) , ']')).
		  ('operands' -> ('&&' join: (Array new: 33000 withAll: 'd'))).
		  ('large patterns' -> ('[' , (repeat value: '"".matches("((a?){99}){33}")' value: 3300) , ']')).
		  ('patterns with groups in each other' -> ('[' , (repeat value: '"".matches("' , (String new: 249 withAll: $() , 'a' , (String new: 249 withAll: $)) , '")' value: 190) , ']')).
		  ('a pattern with thousands of empty parts' -> ('"".matches("(?:(?:a' , ('' join: (Array new: 24000 withAll: '(?:)')) , '){90}){90}")')).
		  ('a long pattern used many times' -> ('cel.bind(p, "' , (String new: 40000 withAll: $a) , '", [' , (repeat value: '"".matches(p)' value: 3900) , '])')).
		  ('sets of letters' -> ('"".matches(r"(?i)' , ('' join: (Array new: 30000 withAll: '\pL')) , '")')).
		  ('entries' -> ('{' , (',' join: ((1 to: 8000) collect: [ :index | index printString , ':1' ])) , '}')) }
]

{ #category : 'running' }
CELLimitTest >> setUp [

	super setUp.
	environment := CELEnvironment extended
]

{ #category : 'private' }
CELLimitTest >> spentBy: aString limit: anInteger [

	| run |
	run := CELRun of: environment bindings: Dictionary new limit: anInteger.
	[ (environment compile: aString) celValueIn: run ] on: CELInterruption do: [ :interruption | interruption return: nil ].
	^ run spent
]

{ #category : 'tests' }
CELLimitTest >> testCostIsCountedBeforeTheWork [
	"An operation that costs too much does not even begin."

	| limit |
	limit := environment limit.
	self assert: (self spentBy: 'lists.range(1000000).size()' limit: limit) > limit
]

{ #category : 'tests' }
CELLimitTest >> testCostWithAWrongVariable [
	"The list has a number that is no `uint`, and this ends the rule."

	| result |
	result := (CELEnvironment new
		           variable: 'numbers' type: 'list<uint>';
		           compile: '1 + 1 == 2 && numbers.size() == 1') evaluateWith: { ('numbers' -> #( 1 -1 )) }.
	self assert: result result kind equals: #overflow.
	self assert: result cost equals: 3
]

{ #category : 'tests' }
CELLimitTest >> testEstimateWarnsOfExpensiveRules [
	"What is stopped when it runs could be refused before. The exceptions are written in the comment of CELRule>>#estimatedCost."

	| exceptions |
	exceptions := #( 'searches that read the rest each time' 'keys with the same hash, handed over' ).
	self expensiveRules reject: [ :each | exceptions includes: each key ] thenDo: [ :each |
			| rule |
			rule := [ environment compile: each value ]
				        on: CELCompilationError
				        do: [ nil ].
			(rule isNotNil and: [ self isStopped: rule ]) ifTrue: [
				self assert: rule estimatedCost largest > environment limit description: each key ] ]
]

{ #category : 'tests' }
CELLimitTest >> testExpensiveRulesAreStopped [
	"The time is generous, because the machine can be busy. Alone, each one takes about three seconds or less."

	self expensiveRules do: [ :each |
			| time |
			time := [
			        [ (environment compile: each value) resultWith: #(  ) ]
				        on: CELCompilationError
				        do: [ :error | error return ] ] timeToRun.
			self assert: time < 15 seconds description: each key , ' takes too long' ]
]

{ #category : 'tests' }
CELLimitTest >> testKeysThatCollideAreCounted [
	"All multiples of this number have the same hash in Pharo, so a dictionary looks at all the keys before it, for each of them."

	| cost |
	cost := [ :factor |
	        (environment compile: ('lists.range(1000).transformMapEntry(i, v, \{v * {1}: v\})' format: { factor })) evaluateWith:
		        #(  ) ].
	self assert: (cost value: 268435456) cost > ((cost value: 1) cost + 400000).
	self assert: (cost value: 268435456) result equals: ((0 to: 999) collect: [ :each | each * 268435456 -> each ]) asDictionary
]

{ #category : 'tests' }
CELLimitTest >> testKeysThatCollideAreCountedInArguments [

	| rule |
	environment function: 'count(map<int, int>) -> int' do: [ :map | map size ].
	rule := environment compile: 'cel.bind(m, lists.range(2000).transformMapEntry(i, v, {v * 268435456: v}), count(m))'.
	self assert: (self isStopped: rule)
]

{ #category : 'tests' }
CELLimitTest >> testLargeRulesCompileInTime [
	"The time is generous, because the machine can be busy. Alone, each one takes about a second or less."

	environment variable: 'd' type: 'dyn'.
	self largeRules do: [ :each |
			| rule time |
			time := [
				        rule := environment compile: each value.
				        rule estimatedCost.
				        rule explainWith: { ('d' -> true) } ] timeToRun.
			self assert: time < 15 seconds description: each key , ' takes too long' ]
]

{ #category : 'tests' }
CELLimitTest >> testLimitErrorSaysTheLimit [

	self
		should: [ (CELEnvironment new
				   limit: 3;
				   compile: '[1, 2].size() > 2') valueWith: {  } ]
		raise: CELLimitExceeded
		whoseDescriptionIncludes: 'The rule costs more than 3'
		description: 'The message has the limit'
]

{ #category : 'tests' }
CELLimitTest >> testLimitHoldsForEachEvaluation [

	| rule |
	environment limit: 30.
	rule := environment compile: '[1, 2, 3].all(x, x > 0)'.
	10 timesRepeat: [ self assert: (rule valueWith: #(  )) ]
]

{ #category : 'tests' }
CELLimitTest >> testLimitStopsARule [

	| rule |
	environment
		variable: 'names' type: 'list<string>';
		limit: 50.
	rule := environment compile: 'names.all(n, n != "")'.
	self assert: (rule valueWith: { ('names' -> #( 'a' 'b' )) }).
	self should: [ rule valueWith: { ('names' -> (Array new: 100 withAll: 'a')) } ] raise: CELLimitExceeded
]

{ #category : 'tests' }
CELLimitTest >> testLimitStopsOtherFunctionsOfTheProgram [
	"A function of the program cannot catch it, because the signal does not go through it."

	environment
		limit: 100;
		function: 'cheap(int) -> int' do: [ :number | number ];
		function: 'dear(int) -> int' cost: 1000 do: [ :number | self fail: 'This must not run' ].
	self assert: ((environment compile: 'cheap(1)') valueWith: #(  )) equals: 1.
	self assert: ((environment compile: 'cheap(dear(1))') resultWith: #(  )) kind equals: #limitExceeded
]

{ #category : 'tests' }
CELLimitTest >> testLongKeysAreCounted [
	"To hash a text reads all of it."

	self assert:
		(self isStopped: (environment compile: ('lists.range(1000).map(x, \{"{1}": x\})' format: { (String new: 20000 withAll: $a) })))
]

{ #category : 'tests' }
CELLimitTest >> testNamesOfTimeZonesAreCounted [
	"The name is read from its beginning to its end, also when it is wrong."

	environment
		variable: 't' type: DateAndTime;
		variable: 'name' type: 'string'.
	#( 'getDate' 'getDayOfMonth' 'getDayOfWeek' 'getDayOfYear' 'getFullYear' 'getHours' 'getMilliseconds' 'getMinutes' 'getMonth'
	   'getSeconds' ) do: [ :function |
			| rule |
			rule := environment compile: 't.' , function , '(name)'.
			self
				assert: (rule evaluateWith: {
							 ('t' -> DateAndTime unixEpoch).
							 ('name' -> (String new: 50000 withAll: $:)) }) cost > 5000
				description: function ]
]

{ #category : 'tests' }
CELLimitTest >> testNoOperatorHidesTheLimit [

	| expensive |
	environment limit: 1000.
	expensive := 'lists.range(1000).all(x, true)'.
	{
		(expensive , ' || true').
		('true && ' , expensive , ' || true').
		(expensive , ' ? 1 : 1').
		('[1].exists(y, ' , expensive , ') || true').
		('[1, 2].exists(y, y == 2 || ' , expensive , ')') } do: [ :each |
			self assert: each -> ((environment compile: each) resultWith: #(  )) kind equals: each -> #limitExceeded ]
]

{ #category : 'tests' }
CELLimitTest >> testPartsWithoutACostAreCountedInALoop [
	"A number or `&&` costs nothing, but a loop with thousands of them does."

	| each |
	#( '[{1}] != []' ',' '{1}' '&&' 'cel.block([{1}], true)' ',' ) pairsDo: [ :text :separator |
			| rule evaluation |
			each := text format: { (separator join: (Array new: 5000 withAll: 'true')) }.
			rule := environment compile: 'lists.range(100).all(x, ' , each , ')'.
			evaluation := rule evaluateWith: #(  ).
			self assert: evaluation result.
			self assert: evaluation cost > 10000.
			self assert: evaluation cost <= rule estimatedCost largest ]
]

{ #category : 'tests' }
CELLimitTest >> testPatternsOfConstantsAreReadOnce [
	"The shape of a constant remembers how large its pattern becomes."

	| rule |
	environment constant: 'P' type: 'string' value: '(a{50}){50}'.
	rule := environment compile: '"".matches(P) && "".matches(P)'.
	self assert: rule estimatedCost largest > 2000.
	self
		assert: rule estimatedCost largest
		equals: (environment compile: '"".matches("(a{50}){50}") && "".matches("(a{50}){50}")') estimatedCost largest
]
