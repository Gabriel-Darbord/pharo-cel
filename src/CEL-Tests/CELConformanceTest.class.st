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
CELConformanceTest >> testConversions [

	self assertAllPassIn: 'conversions'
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
CELConformanceTest >> testLogic [

	self assertAllPassIn: 'logic'
]

{ #category : 'tests' }
CELConformanceTest >> testMacros [

	self assertAllPassIn: 'macros'
]

{ #category : 'tests' }
CELConformanceTest >> testNamespace [

	self assertAllPassIn: 'namespace'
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
CELConformanceTest >> testString [

	self assertAllPassIn: 'string'
]

{ #category : 'tests' }
CELConformanceTest >> testTimestamps [

	self assertAllPassIn: 'timestamps'
]
