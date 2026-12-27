"
I run the official suite, one file in each test. See CELConformanceSuite for those that do not pass.
"
Class {
	#name : 'CELConformanceTest',
	#superclass : 'TestCase',
	#category : 'CEL-Tests-Conformance',
	#package : 'CEL-Tests',
	#tag : 'Conformance'
}

{ #category : 'private' }
CELConformanceTest >> assertAllPassIn: aFileName [
	"The message names each case that failed, with its reason."

	self assertEmpty: (CELConformanceSuite new failuresOf: aFileName)
]

{ #category : 'tests' }
CELConformanceTest >> testBasic [

	self assertAllPassIn: 'basic'
]

{ #category : 'tests' }
CELConformanceTest >> testBindingsExtension [

	self assertAllPassIn: 'bindings_ext'
]

{ #category : 'tests' }
CELConformanceTest >> testBlockExtension [

	self assertAllPassIn: 'block_ext'
]

{ #category : 'tests' }
CELConformanceTest >> testComparisons [

	self assertAllPassIn: 'comparisons'
]

{ #category : 'tests' }
CELConformanceTest >> testConversions [

	self assertAllPassIn: 'conversions'
]

{ #category : 'tests' }
CELConformanceTest >> testDynamic [

	self assertAllPassIn: 'dynamic'
]

{ #category : 'tests' }
CELConformanceTest >> testEncodersExtension [

	self assertAllPassIn: 'encoders_ext'
]

{ #category : 'tests' }
CELConformanceTest >> testEnums [

	self assertAllPassIn: 'enums'
]

{ #category : 'tests' }
CELConformanceTest >> testFields [

	self assertAllPassIn: 'fields'
]

{ #category : 'tests' }
CELConformanceTest >> testFpMath [

	self assertAllPassIn: 'fp_math'
]

{ #category : 'tests' }
CELConformanceTest >> testIntegerMath [

	self assertAllPassIn: 'integer_math'
]

{ #category : 'tests' }
CELConformanceTest >> testLists [

	self assertAllPassIn: 'lists'
]

{ #category : 'tests' }
CELConformanceTest >> testListsExtension [

	self assertAllPassIn: 'lists_ext'
]

{ #category : 'tests' }
CELConformanceTest >> testLogic [

	self assertAllPassIn: 'logic'
]

{ #category : 'tests' }
CELConformanceTest >> testMacros [

	self assertAllPassIn: 'macros'
]

{ #category : 'tests' }
CELConformanceTest >> testMacros2 [

	self assertAllPassIn: 'macros2'
]

{ #category : 'tests' }
CELConformanceTest >> testManifest [
	"Every test of the suite runs: these are all the files, with the number of the tests in each one. A test has its own path."

	| suite counts |
	suite := CELConformanceSuite new.
	counts := Dictionary new.
	suite fileNames do: [ :name | counts at: name put: (suite casesOf: name) size ].
	self assert: counts equals: (Dictionary newFromPairs:
			 #( 'basic' 42 'bindings_ext' 8 'block_ext' 37 'comparisons' 524 'conversions' 109 'dynamic' 226 'encoders_ext' 4 'enums'
			    39 'fields' 60 'fp_math' 30 'integer_math' 64 'lists' 39 'lists_ext' 52 'logic' 30 'macros' 44 'macros2' 46 'math_ext'
			    199 'namespace' 14 'network_ext' 69 'optionals' 112 'parse' 219 'plumbing' 5 'proto2' 118 'proto2_ext' 18 'proto3' 129 'regex_ext'
			    56 'sets_ext' 112 'string' 51 'string_ext' 216 'timestamps' 94 'type_deduction' 106 'unknowns' 0 'wrappers' 51 )).
	self assert: (suite allCases collect: [ :case | case path ] as: Set) size equals: 2923.
	self assertEmpty: suite exceptions
]

{ #category : 'tests' }
CELConformanceTest >> testMathExtension [

	self assertAllPassIn: 'math_ext'
]

{ #category : 'tests' }
CELConformanceTest >> testNamespace [

	self assertAllPassIn: 'namespace'
]

{ #category : 'tests' }
CELConformanceTest >> testNetworkExtension [

	self assertAllPassIn: 'network_ext'
]

{ #category : 'tests' }
CELConformanceTest >> testOptionals [

	self assertAllPassIn: 'optionals'
]

{ #category : 'tests' }
CELConformanceTest >> testParse [

	self assertAllPassIn: 'parse'
]

{ #category : 'tests' }
CELConformanceTest >> testPlumbing [

	self assertAllPassIn: 'plumbing'
]

{ #category : 'tests' }
CELConformanceTest >> testProto2 [

	self assertAllPassIn: 'proto2'
]

{ #category : 'tests' }
CELConformanceTest >> testProto2Extension [

	self assertAllPassIn: 'proto2_ext'
]

{ #category : 'tests' }
CELConformanceTest >> testProto3 [

	self assertAllPassIn: 'proto3'
]

{ #category : 'tests' }
CELConformanceTest >> testRegexExtension [

	self assertAllPassIn: 'regex_ext'
]

{ #category : 'tests' }
CELConformanceTest >> testSetsExtension [

	self assertAllPassIn: 'sets_ext'
]

{ #category : 'tests' }
CELConformanceTest >> testString [

	self assertAllPassIn: 'string'
]

{ #category : 'tests' }
CELConformanceTest >> testStringExtension [

	self assertAllPassIn: 'string_ext'
]

{ #category : 'tests' }
CELConformanceTest >> testTimestamps [

	self assertAllPassIn: 'timestamps'
]

{ #category : 'tests' }
CELConformanceTest >> testTypeDeduction [

	self assertAllPassIn: 'type_deduction'
]

{ #category : 'tests' }
CELConformanceTest >> testWantedErrorsAreNoMissingNames [
	"A test that wants an error would also pass if the library did not know its messages. So only a test that is about the types can be refused before it runs, and only the tests about unknown names can find an unknown name."

	| cases |
	self timeLimit: 2 minutes.
	cases := CELConformanceSuite new allCases select: [ :case | case wantsError ].
	self
		assert: (cases select: [ :case | case refusal isNotNil ] thenCollect: [ :case | case path ]) asArray
		equals: #( 'network_ext/ip_type/is_ip_cidr_compile_error' ).
	self
		assertCollection: (cases
				 select: [ :case | case refusal isNil and: [ case outcome isUnknown not and: [ case outcome kind == #undeclaredReference ] ] ]
				 thenCollect: [ :case | case path ])
		hasSameElements: #( 'basic/variables/self_eval_unbound_lookup' 'basic/functions/unbound' 'comparisons/bound/null_lt_right_no_such_overload' 'conversions/type/dyn_no_denotation' )
]

{ #category : 'tests' }
CELConformanceTest >> testWrappers [

	self assertAllPassIn: 'wrappers'
]
