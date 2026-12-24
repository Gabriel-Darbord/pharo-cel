"
I test the messages of Protobuf that stand for a value of CEL. See CELMessageType.
"
Class {
	#name : 'CELMessageTest',
	#superclass : 'TestCase',
	#category : 'CEL-Tests-Tests',
	#package : 'CEL-Tests',
	#tag : 'Tests'
}

{ #category : 'asserting' }
CELMessageTest >> assert: aString failsWith: aSymbol [
	"The type checker could refuse some of them already."

	self assert: aString -> ((CELEnvironment extended compileUnchecked: aString) resultWith: {  }) kind equals: aString -> aSymbol
]

{ #category : 'asserting' }
CELMessageTest >> assert: aString gives: anObject [

	self assert: (CEL evaluate: aString) equals: anObject
]

{ #category : 'tests' }
CELMessageTest >> testContainerIsAPrefixOfTheName [

	self assert: ((CELEnvironment new
			  container: 'google.protobuf';
			  compile: 'Int64Value{value: 3}') valueWith: {  }) equals: 3
]

{ #category : 'tests' }
CELMessageTest >> testCostIsWithinTheEstimate [

	#( 'google.protobuf.Int64Value{value: 1 + 1}' 'google.protobuf.Struct{fields: {"a": [1, 2, 3], "b": {"c": b"abcdefghijkl"}}}'
	   'google.protobuf.StringValue{value: "abc"} + "d"' ) do: [ :each |
			| rule cost |
			rule := CELEnvironment new compile: each.
			cost := (rule evaluateWith: Dictionary new) cost.
			self assert: cost <= rule estimatedCost largest.
			self assert: cost >= rule estimatedCost smallest ]
]

{ #category : 'tests' }
CELMessageTest >> testFloatHas32Bits [

	self assert: 'google.protobuf.FloatValue{value: 0.1}' gives: 0.10000000149011612.
	self assert: 'google.protobuf.FloatValue{value: 1e300}' gives: Float infinity.
	self assert: 'google.protobuf.FloatValue{value: 1e-46}' gives: 0.0
]

{ #category : 'tests' }
CELMessageTest >> testLastFieldOfAValueCounts [

	self assert: 'google.protobuf.Value{number_value: 1.0, string_value: "a"}' gives: 'a'.
	self assert: 'google.protobuf.Value{string_value: "a", null_value: google.protobuf.NullValue.NULL_VALUE}' gives: nil
]

{ #category : 'tests' }
CELMessageTest >> testMistakes [

	self assert: 'google.protobuf.Int64Value{value: 3u}' failsWith: #typeMismatch.
	self assert: 'google.protobuf.Int64Value{number: 3}' failsWith: #noSuchField.
	self assert: 'google.protobuf.Any{}' failsWith: #invalidArgument.
	self assert: 'my.Message{}' failsWith: #undeclaredReference
]

{ #category : 'tests' }
CELMessageTest >> testNumbersOutOfRange [

	#( 'Int32Value{value: 2147483648}' 'Int32Value{value: -2147483649}' 'UInt32Value{value: 4294967296u}' 'Timestamp{nanos: 1000000000}'
	   'Timestamp{seconds: 253402300800}' 'Duration{nanos: -1000000000}' ) do: [ :each |
		self assert: 'google.protobuf.' , each failsWith: #overflow ]
]

{ #category : 'tests' }
CELMessageTest >> testOptionalFields [

	self assert: 'google.protobuf.Int64Value{?value: optional.of(3)}' gives: 3.
	self assert: 'google.protobuf.Int64Value{?value: optional.none()}' gives: 0.
	self assert: 'google.protobuf.Int64Value{?value: 3}' failsWith: #noSuchOverload
]

{ #category : 'tests' }
CELMessageTest >> testTypeCheckerKnowsTheFields [

	#( 'google.protobuf.Int64Value{value: "a"}' 'google.protobuf.Int64Value{number: 1}' 'my.Message{}' 'google.protobuf.Struct{fields: {1: 2}}'
	   'google.protobuf.Int64Value{value: 1}.value' ) do: [ :each |
		self should: [ CELEnvironment extended compile: each ] raise: CELTypeError ]
]

{ #category : 'tests' }
CELMessageTest >> testTypes [

	{
		('google.protobuf.StringValue{}' -> 'string_wrapper').
		('google.protobuf.Timestamp{}' -> 'timestamp').
		('google.protobuf.Struct{}' -> 'map<string,dyn>').
		('google.protobuf.Value{}' -> 'dyn') } do: [ :each | self assert: (CELEnvironment new compile: each key) type printString equals: each value ]
]

{ #category : 'tests' }
CELMessageTest >> testValuesOfJSON [

	self assert: 'google.protobuf.Value{}' gives: nil.
	self assert: 'google.protobuf.Struct{fields: {"a": 1, "b": [b"a", 2u, null]}}' gives: { ('a' -> 1.0). ('b' -> #( 'YQ==' 2.0 nil )) } asDictionary.
	self assert: 'google.protobuf.Value{list_value: [timestamp(0), duration("1m"), 9007199254740992]}'
		gives: #( '1970-01-01T00:00:00Z' '60s' '9007199254740992' )
]

{ #category : 'tests' }
CELMessageTest >> testWhatHasNoFormInJSON [

	self assert: 'google.protobuf.Value{list_value: [type(1)]}' failsWith: #typeMismatch.
	self assert: 'google.protobuf.Value{list_value: [{1: 2}]}' failsWith: #typeMismatch
]

{ #category : 'tests' }
CELMessageTest >> testWrapperIsItsValue [

	self assert: 'google.protobuf.Int64Value{value: 3} + 4' gives: 7.
	self assert: 'google.protobuf.StringValue{value: "a"}.size()' gives: 1.
	self assert: 'google.protobuf.BoolValue{}' gives: false.
	self assert: 'google.protobuf.UInt32Value{value: 4294967295u}' gives: 4294967295
]
