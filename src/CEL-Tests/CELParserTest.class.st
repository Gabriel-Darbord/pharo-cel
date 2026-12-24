"
I test the reading and the printing of expressions, and what a syntax error says.
"
Class {
	#name : 'CELParserTest',
	#superclass : 'TestCase',
	#category : 'CEL-Tests-Syntax',
	#package : 'CEL-Tests',
	#tag : 'Syntax'
}

{ #category : 'private' }
CELParserTest >> assert: aText failsAtLine: line column: column expecting: anExpectation [

	self should: [ CELParser parse: aText ] raise: CELSyntaxError withExceptionDo: [ :error |
			self
				assert: {
						error line.
						error column }
				equals: {
						line.
						column }.
			self assert: error expected equals: anExpectation ]
]

{ #category : 'private' }
CELParserTest >> assert: aText printsAs: anotherText [
	"What is printed must also mean the same when it is read again."

	| printed |
	printed := (CELParser parse: aText) printString.
	self assert: printed equals: anotherText.
	self assert: (CELParser parse: printed) printString equals: anotherText
]

{ #category : 'asserting' }
CELParserTest >> assertPrintsForReading: aText [
	"What is printed must mean the same when it is read again. A text that cannot be read says nothing about printing."

	| printed |
	printed := ([ CELParser parse: aText ] on: CELSyntaxError do: [ ^ self ]) printString.
	self assert: (CELParser parse: printed) printString equals: printed
]

{ #category : 'tests - texts' }
CELParserTest >> testBytes [

	self assert: (self valueOf: 'b"a\xff\377"') equals: #[ 97 255 255 ].
	self assert: (self valueOf: 'b"' , (String with: (Character value: 233)) , '"') equals: #[ 195 169 ].
	self assert: (self valueOf: 'bR"\n"') equals: #[ 92 110 ]
]

{ #category : 'tests - errors' }
CELParserTest >> testCommas [

	#( '[,]' '[a,]' '{,}' '{a:b,}' 't{,}' 't{a:b,}' ) do: [ :text | CELParser parse: text ].
	#( '[,,]' '[a,,b]' '[,a]' 'f(a,)' 'f(,)' ) do: [ :text | self should: [ CELParser parse: text ] raise: CELSyntaxError ]
]

{ #category : 'tests - names' }
CELParserTest >> testComments [

	self assert: '1 // one' , String lf , '+ 2 // two' printsAs: '1 + 2'.
	self assert: '1 // one' , String cr , '+ 2' printsAs: '1 + 2'
]

{ #category : 'tests - limits' }
CELParserTest >> testDepth [
	"What makes a deep tree is refused, whether or not the text shows it with brackets."

	{
		((String new: 100000 withAll: $() , '1').
		(String new: 90000 withAll: $[).
		((String new: 90000 withAll: $!) , 'a').
		((String new: 90000 withAll: $-) , 'a').
		('+' join: (Array new: 5000 withAll: 'a')).
		('.' join: (Array new: 5000 withAll: 'a')).
		('a' , ('' join: (Array new: 5000 withAll: '[0]'))).
		(('' join: (Array new: 5000 withAll: 'a ? b : ')) , 'c').
		('' join: (Array new: 5000 withAll: '[1].map(x, ')) } do: [ :text |
		self should: [ CELParser parse: text ] raise: CELSyntaxError ]
]

{ #category : 'tests - errors' }
CELParserTest >> testErrorKnowsLineAndColumn [

	self
		assert: 'user.age >= '
		failsAtLine: 1
		column: 13
		expecting: 'an expression'.
	self
		assert: 'a &&' , String lf , '  * b'
		failsAtLine: 2
		column: 3
		expecting: 'an expression'.
	self
		assert: 'a &&' , String crlf , '  * b'
		failsAtLine: 2
		column: 3
		expecting: 'an expression'.
	self
		assert: 'a &&' , String cr , '  * b'
		failsAtLine: 2
		column: 3
		expecting: 'an expression'
]

{ #category : 'tests - errors' }
CELParserTest >> testErrorKnowsWhatWasExpected [

	self
		assert: 'f(a'
		failsAtLine: 1
		column: 4
		expecting: '"," or ")"'.
	self
		assert: '(a'
		failsAtLine: 1
		column: 3
		expecting: '")"'.
	self
		assert: '[a b]'
		failsAtLine: 1
		column: 4
		expecting: '"," or "]"'.
	self
		assert: '{a}'
		failsAtLine: 1
		column: 3
		expecting: '":"'.
	self
		assert: 'a ? b'
		failsAtLine: 1
		column: 6
		expecting: '":"'.
	self
		assert: 'a b'
		failsAtLine: 1
		column: 3
		expecting: 'an operator or the end'.
	self
		assert: 'a.1'
		failsAtLine: 1
		column: 2
		expecting: 'an operator or the end'.
	self
		assert: 'a."b"'
		failsAtLine: 1
		column: 3
		expecting: 'the name of a field'.
	self
		assert: '"abc'
		failsAtLine: 1
		column: 1
		expecting: '"'
]

{ #category : 'tests - errors' }
CELParserTest >> testErrorPrintsPlaceAndProblem [

	self
		should: [ CELParser parse: 'a +' ]
		raise: CELSyntaxError
		withExceptionDo: [ :error |
		self assert: error messageText equals: 'Line 1, column 4: Found the end of the text, but expected an expression' ]
]

{ #category : 'tests - limits' }
CELParserTest >> testLongChainsOfLogicAreNotDeep [

	| node |
	node := CELParser parse: (' || ' join: (Array new: 5000 withAll: 'a')).
	self assert: node operands size equals: 5000.
	self assert: node depth equals: 2
]

{ #category : 'tests - macros' }
CELParserTest >> testMacroDependsOnTheNumberOfArguments [

	self assert: (CELParser parse: 'a.all(x, x)') class equals: CELQuantifierNode.
	self assert: (CELParser parse: 'a.all(x)') class equals: CELCallNode.
	self assert: (CELParser parse: 'all(x, x)') class equals: CELCallNode.
	self assert: (CELParser parse: 'a.has(b.c)') class equals: CELCallNode
]

{ #category : 'tests - macros' }
CELParserTest >> testMacroNeedsASimpleName [

	self
		assert: '[1].all(1, true)'
		failsAtLine: 1
		column: 9
		expecting: 'a simple name'.
	self
		assert: '[1].all(.x, true)'
		failsAtLine: 1
		column: 9
		expecting: 'a simple name'.
	self
		assert: 'has(a)'
		failsAtLine: 1
		column: 5
		expecting: 'the selection of a field'
]

{ #category : 'tests - names' }
CELParserTest >> testNamesBetweenBackticks [

	self assert: 'a.`b-c`.`d`' printsAs: 'a.`b-c`.d'.
	self assert: 'a.`in`' printsAs: 'a.`in`'.
	self
		assert: 'a.`b`()'
		failsAtLine: 1
		column: 6
		expecting: 'an operator or the end'.
	self
		assert: '`a`'
		failsAtLine: 1
		column: 1
		expecting: 'an expression'
]

{ #category : 'tests - errors' }
CELParserTest >> testNotInTheGrammar [

	#( '' '!-x' '-!x' 'a == ' '"\q"' '"\ud800"' '"\U00110000"' '"\400"' 'b"\u0041"' 'a.in' 'if' 'f(1)(2)' '(a){b: 1}' 'a = b' 'a & b'
	   '#' ) do: [ :text | self should: [ CELParser parse: text ] raise: CELSyntaxError ]
]

{ #category : 'tests - numbers' }
CELParserTest >> testNumbers [

	self assert: (self valueOf: '-9223372036854775808') equals: -9223372036854775808.
	self assert: (self valueOf: '0x7fFFffffffffffff') equals: 9223372036854775807.
	self assert: (self valueOf: '18446744073709551615u') equals: (CELUnsigned value: 18446744073709551615).
	self assert: (self valueOf: '.5') equals: 0.5.
	self assert: (self valueOf: '-2.5e-1') equals: -0.25.
	self assert: (self valueOf: '1e3') isFloat
]

{ #category : 'tests - numbers' }
CELParserTest >> testNumbersThatDoNotFit [

	#( '9223372036854775808' '-9223372036854775809' '18446744073709551616u' '0x10000000000000000' '1e309' ) do: [ :text |
			self
				assert: text
				failsAtLine: 1
				column: ((text beginsWith: '-')
						 ifTrue: [ 2 ]
						 ifFalse: [ 1 ])
				expecting: nil ].
	self
		assert: (String new: 90000 withAll: $9)
		failsAtLine: 1
		column: 1
		expecting: nil
]

{ #category : 'tests - limits' }
CELParserTest >> testOptionalSyntaxCanBeOff [

	#( 'a.?b' 'a[?0]' '[?a]' '{?a: b}' 't{?a: b}' ) do: [ :text |
			self assert: text printsAs: text.
			self
				should: [
						CELParser new
							allowsOptionals: false;
							parse: text ]
				raise: CELSyntaxError ]
]

{ #category : 'tests - macros' }
CELParserTest >> testOwnMacro [

	| macro node |
	macro := CELMacro function: 'my.twice' arguments: 1 expansion: [ :call |
			         call expandedTo: (CELOperatorNode new
					          function: '_+_';
					          arguments: {
							          (call argument: 1).
							          (call argument: 1) };
					          yourself) ].
	node := CELParser new
		        macros: { macro };
		        parse: 'my.twice(x)'.
	self assert: node printString equals: 'my.twice(x)'.
	self assert: node expansion printString equals: 'x + x'
]

{ #category : 'tests - printing' }
CELParserTest >> testPrintMacrosAsTheyWereWritten [

	self assert: 'a.map(x,x>1,x*2).exists_one( y , has(y.z) )' printsAs: 'a.map(x, x > 1, x * 2).exists_one(y, has(y.z))'
]

{ #category : 'tests - printing' }
CELParserTest >> testPrintNegativeNumbers [
	"The sign belongs to a number, but not to the opposite of a number."

	self assert: '- 1' printsAs: '-1'.
	self assert: '-(1)' printsAs: '-(1)'.
	self assert: '--1' printsAs: '--1'.
	self assert: '-(1.abs())' printsAs: '-(1.abs())'.
	self assert: '(-1).abs()' printsAs: '-1.abs()'.
	self assert: '-1u' printsAs: '-1u'.
	self assert: '-x.y' printsAs: '-x.y'
]

{ #category : 'tests - printing' }
CELParserTest >> testPrintOnlyNeededParentheses [

	self assert: '((a+b))*c' printsAs: '(a + b) * c'.
	self assert: '(a*b)+c' printsAs: 'a * b + c'.
	self assert: 'a-(b-c)-d' printsAs: 'a - (b - c) - d'.
	self assert: '(a&&b)||(c||d)' printsAs: 'a && b || (c || d)'.
	self assert: '(a ? b : c) ? d : (e ? f : g)' printsAs: '(a ? b : c) ? d : e ? f : g'.
	self assert: '(a.b).c[(0)]' printsAs: 'a.b.c[0]'.
	self assert: '!(a && b)' printsAs: '!(a && b)'
]

{ #category : 'tests - printing' }
CELParserTest >> testPrintOtherLiterals [

	self assert: '[1.0, 1e6, 0xFFu, null, true]' printsAs: '[1.0, 1e+06, 255u, null, true]'.
	self assert: '[?a, b,]' printsAs: '[?a, b]'.
	self assert: '{?a: b, 1: {},}' printsAs: '{?a: b, 1: {}}'.
	self assert: '.a.b{c: 1, ?`d-e`: 2}' printsAs: '.a.b{c: 1, ?`d-e`: 2}'
]

{ #category : 'tests' }
CELParserTest >> testPrintRandomRules [

	(CELComparedCase casesIn: (CELRepository fileNamed: 'conformance/cel-go/expressions.jsonl')) do: [ :case |
		self assertPrintsForReading: case expression ]
]

{ #category : 'tests - printing' }
CELParserTest >> testPrintTexts [

	self assert: '''it\''s "\n"''' printsAs: '"it''s \"\n\""'.
	self assert: 'r"\d"' printsAs: '"\\d"'.
	self assert: '"\u0001\x7f"' printsAs: '"\x01\x7F"'.
	self assert: 'b"a\xffb"' printsAs: 'b"a\xFFb"'
]

{ #category : 'tests' }
CELParserTest >> testPrintTheRulesOfTheOfficialSuite [

	| suite |
	suite := CELConformanceSuite new.
	suite fileNames do: [ :name | (suite casesOf: name) do: [ :case | self assertPrintsForReading: case expression ] ]
]

{ #category : 'tests - names' }
CELParserTest >> testReservedWords [

	self
		assert: 'if'
		failsAtLine: 1
		column: 1
		expecting: 'another name'.
	self
		assert: 'while(a)'
		failsAtLine: 1
		column: 1
		expecting: 'another name'.
	self assert: 'a.if.package()' printsAs: 'a.if.package()'
]

{ #category : 'tests - limits' }
CELParserTest >> testSize [

	self should: [ CELParser parse: (String new: 100001 withAll: Character space) , '1' ] raise: CELSyntaxError.
	self
		assert: (CELParser new
				 maximumSize: 5;
				 parse: '1 + 2') printString
		equals: '1 + 2'.
	self
		should: [
				CELParser new
					maximumSize: 4;
					parse: '1 + 2' ]
		raise: CELSyntaxError
]

{ #category : 'tests - texts' }
CELParserTest >> testStringEscapes [

	self
		assert: ((self valueOf: '"\a\b\f\n\r\t\v\\\?\"\''\`"') collect: [ :each | each codePoint ] as: Array)
		equals: #( 7 8 12 10 13 9 11 92 63 34 39 96 ).
	self assert: (self valueOf: '"\x41\X42\103\u0044\U00000045"') equals: 'ABCDE'.
	self assert: (self valueOf: '"\U0001F431"') first codePoint equals: 16r1F431.
	self assert: (self valueOf: 'r"\n"') equals: '\n'
]

{ #category : 'tests - texts' }
CELParserTest >> testStringForms [

	#( '"abc"' '''abc''' '"""abc"""' '''''''abc''''''' 'r"abc"' 'R''abc''' ) do: [ :text |
		self assert: (self valueOf: text) equals: 'abc' ].
	self assert: (self valueOf: ('"""a{1}"b"-"""' format: { String lf })) equals: ('a{1}"b"-' format: { String lf })
]

{ #category : 'private' }
CELParserTest >> valueOf: aText [

	^ (CELParser parse: aText) value
]
