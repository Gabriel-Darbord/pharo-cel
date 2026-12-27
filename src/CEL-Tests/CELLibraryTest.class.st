"
I test what the official suite does not cover of the extension libraries: the functions that it does not name, and the values at the edges.

```smalltalk
CELLibraryTest suite run
```
"
Class {
	#name : 'CELLibraryTest',
	#superclass : 'TestCase',
	#category : 'CEL-Tests-Tests',
	#package : 'CEL-Tests',
	#tag : 'Tests'
}

{ #category : 'tests' }
CELLibraryTest >> assert: aText failsWith: aSymbol [

	self
		should: [ CEL evaluate: aText ]
		raise: CELEvaluationError
		withExceptionDo: [ :error | self assert: error kind equals: aSymbol ]
]

{ #category : 'tests' }
CELLibraryTest >> assert: aText gives: anObject [

	self assert: (CEL evaluate: aText) equals: anObject
]

{ #category : 'tests' }
CELLibraryTest >> testAddresses [

	self assert: 'string(ip("64:ff9b::1.2.3.4"))' gives: '64:ff9b::102:304'.
	self assert: 'cidr("10.0.0.5/8").masked() == cidr("10.0.0.0/8")' gives: true.
	self assert: 'cidr("10.0.0.0/8").containsIP("10.2.3.4")' gives: true.
	#( '"::ffff:1.2.3.4"' '"fe80::1%en0"' '"1.2.3"' '"01.2.3.4"' '"1:2:3:4:5:6:7:8:9"' '"1::2::3"' '""' ) do: [ :text |
			self assert: 'isIP(' , text , ')' gives: false.
			self assert: 'ip(' , text , ')' failsWith: #invalidArgument ]
]

{ #category : 'tests' }
CELLibraryTest >> testAllExtensionsAreFound [

	self assertCollection: CELLibrary extensions hasSameElements: {
			CELBindingsLibrary.
			CELBlockLibrary.
			CELComprehensionsLibrary.
			CELEncodersLibrary.
			CELListsLibrary.
			CELMathLibrary.
			CELNetworkLibrary.
			CELOptionalLibrary.
			CELProtobufLibrary.
			CELRegexLibrary.
			CELSetsLibrary.
			CELStringsLibrary }
]

{ #category : 'tests' }
CELLibraryTest >> testDecodeLines [

	self assert: 'base64.decode("fn5+\r\nPw==\n")' gives: #[ 126 126 126 63 ]
]

{ #category : 'tests' }
CELLibraryTest >> testEncoders [

	self assert: 'base64.encode(b"~~~?")' gives: 'fn5+Pw=='.
	self assert: 'base64.encodeUrl(b"~~~?")' gives: 'fn5-Pw=='.
	self assert: 'base64.decode("fn5+Pw")' gives: #[ 126 126 126 63 ].
	self assert: 'base64.decodeUrl("fn5-Pw==")' gives: #[ 126 126 126 63 ].
	self assert: 'base64.decode("")' gives: #[  ].
	#( 'a' 'fn5-' 'fn5+P' 'fn5+Pw=' 'fn=5' 'fn5+ ' ) do: [ :text |
		self assert: 'base64.decode("' , text , '")' failsWith: #invalidArgument ]
]

{ #category : 'tests' }
CELLibraryTest >> testLists [

	self assert: '[1, [2, [3]]].flatten()' gives: #( 1 2 #( 3 ) ).
	self assert: '[[1], [1.0], [2]].distinct()' gives: #( #( 1 ) #( 2 ) ).
	self assert: '["b", "a", "c"].sortBy(x, x == "c" ? "0" : x)' gives: #( 'c' 'a' 'b' ).
	self assert: '[1, "a"].sort()' failsWith: #invalidArgument.
	self assert: '[1, [2]].flatten(-1)' failsWith: #invalidArgument.
	self assert: 'lists.range(1000001)' failsWith: #invalidArgument
]

{ #category : 'tests' }
CELLibraryTest >> testNaNHasNoOrder [

	#( 'math.greatest(0.0 / 0.0, 1.0)' 'math.greatest(1.0, 0.0 / 0.0, 2.0)' 'math.least([0.0 / 0.0, -1.0, 1.0])' ) do: [ :text |
		self assert: text failsWith: #invalidArgument ]
]

{ #category : 'tests' }
CELLibraryTest >> testNoExtensionUnlessAsked [

	#( '[1].hasAll([1])' '"a".charAt(0)' 'math.abs(1)' 'optional.none()' 'cel.bind(x, 1, x)' '{"a": 1}[?"a"]' ) do: [ :text |
			self should: [ CELEnvironment new compile: text ] raise: CELCompilationError.
			CELEnvironment extended compile: text ]
]

{ #category : 'tests' }
CELLibraryTest >> testNumbers [

	self assert: 'math.sqrt(16)' gives: 4.0.
	self assert: 'math.isNaN(math.sqrt(-1.0))' gives: true.
	self assert: 'math.greatest(1, 2u, 3.5)' gives: 3.5.
	self assert: 'math.bitShiftLeft(1, 64)' gives: 0.
	self assert: 'math.bitShiftRight(-1, 1)' gives: SmallInteger maxVal * 8 + 7.
	self assert: 'math.round(-2.5)' gives: -3.0.
	self assert: 'math.abs(-9223372036854775808)' failsWith: #overflow.
	self assert: 'math.bitShiftLeft(1, -1)' failsWith: #invalidArgument
]

{ #category : 'tests' }
CELLibraryTest >> testNumbersAsText [
	"A number that is half way goes to the even digit. The number is the exact value of the double, not the text that wrote it."

	self assert: '"%.0f %.0f %.0f".format([0.5, 1.5, 2.5])' gives: '0 2 2'.
	self assert: '"%.2f".format([1.005])' gives: '1.00'.
	self assert: '"%.1f %f".format([-0.04, -0.0])' gives: '-0.0 -0.000000'.
	self assert: '"%e".format([9.9999999])' gives: '1.000000e+01'.
	self assert: '"%.2e %.3e".format([0.0009999, 0.0])' gives: '1.00e-03 0.000e+00'.
	self assert: '"%f %f %d".format([0.0 / 0.0, 1.0 / 0.0, -1.0 / 0.0])' gives: 'NaN Infinity -Infinity'.
	self assert: '"%x %X %b %o".format([-255, "hi", 5, 8u])' gives: '-ff 6869 101 10'
]

{ #category : 'tests' }
CELLibraryTest >> testRegularExpressions [

	self assert: 'regex.replace("2024-02", "([0-9]+)-([0-9]+)", "\\2/\\1")' gives: '02/2024'.
	self assert: 'regex.replace("aaa", "a", "b", 2)' gives: 'bba'.
	self assert: 'regex.replace("abcdefghijk", "(a)(b)(c)(d)(e)(f)(g)(h)(i)(j)(k)", "\\9\\1\\0")' gives: 'iaabcdefghijk'.
	self assert: 'regex.extractAll("a1b22", "[0-9]+")' gives: #( '1' '22' ).
	self assert: 'regex.extract("abc", "x").hasValue()' gives: false.
	self assert: 'regex.replace("a", "a", "\\9")' failsWith: #invalidArgument.
	self assert: '"x".matches("(?=x)")' failsWith: #invalidArgument
]

{ #category : 'tests' }
CELLibraryTest >> testSetsOfLists [

	#( '[1, 2].hasAll([1u])' '[1, 2].hasAny([3, 2.0])' '[1, 2].hasOnly([1, 2, 3])' '[1, 1, 2].hasExactly([2, 1])'
	   '[].hasAll([])' '![].hasAny([])' '![1].hasAll([1, 2])' '![1, 4].hasOnly([1])' ) do: [ :text | self assert: text gives: true ]
]

{ #category : 'tests' }
CELLibraryTest >> testSignOfZero [

	self assert: 'string(math.ceil(-0.5))' gives: '-0'.
	self assert: 'string(math.floor(-0.0))' gives: '-0'.
	self assert: 'string(math.sign(-0.0))' gives: '0'.
	self assert: 'string(math.abs(-0.0))' gives: '0'
]

{ #category : 'tests' }
CELLibraryTest >> testSplitAndReplace [

	self assert: '"abc".split("")' gives: #( 'a' 'b' 'c' ).
	self assert: '"abc".split("", 2)' gives: #( 'a' 'bc' ).
	self assert: '"abc".split("", 0)' gives: #(  ).
	self assert: '"".split(",")' gives: #( '' ).
	self assert: '"a,b,c".split(",", 2)' gives: #( 'a' 'b,c' ).
	self assert: '"ab".replace("", "-")' gives: '-a-b-'.
	self assert: '"ab".replace("", "-", 2)' gives: '-a-b'.
	self assert: '"aaa".replace("aa", "b", -1)' gives: 'ba'
]

{ #category : 'tests' }
CELLibraryTest >> testValuesAsText [

	self assert: '"%s".format([{"b": 1, "a": [1.5, null, true, int]}])' gives: '{a: [1.5, null, true, int], b: 1}'.
	self assert: '"100%% of %s".format([duration("1500ms")])' gives: '100% of 1.5s'.
	#( '"%s".format([])' '"%z".format([1])' '"%".format([1])' '"%d".format(["a"])' '"%.101f".format([1.0])' '"%s".format([optional.none()])' )
		do: [ :text | self assert: text failsWith: #invalidArgument ]
]
