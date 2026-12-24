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
CELConformanceTest >> testWhatIsLeftOut [
	"The tests that use messages which the suite defines itself. The page docs/conformance.md has the same numbers."

	| suite leftOut |
	suite := CELConformanceSuite new.
	leftOut := Dictionary new.
	suite fileNames do: [ :name |
			| count |
			count := (suite casesOf: name) count: [ :case | suite isException: case ].
			count = 0 ifFalse: [ leftOut at: name put: count ] ].
	self assert: leftOut equals: (Dictionary newFromPairs:
			 #( 'block_ext' 12 'comparisons' 44 'dynamic' 154 'enums' 39 'optionals' 11 'parse' 26 'proto2' 106 'proto2_ext' 18 'proto3'
			    126 'sets_ext' 12 'string_ext' 3 'type_deduction' 37 'wrappers' 36 ))
]

{ #category : 'tests' }
CELConformanceTest >> testWrappers [

	self assertAllPassIn: 'wrappers'
]
