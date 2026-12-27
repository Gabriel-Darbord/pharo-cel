"
I compare the library with cel-go on random expressions. The file conformance/cel-go/expressions.jsonl holds a small number of them, with what cel-go answers.
"
Class {
	#name : 'CELComparisonTest',
	#superclass : 'TestCase',
	#category : 'CEL-Tests-Conformance',
	#package : 'CEL-Tests',
	#tag : 'Conformance'
}

{ #category : 'asserting' }
CELComparisonTest >> assertCostIsWithinTheEstimate: cases [

	| shared |
	shared := cases first class sharedEnvironment.
	cases do: [ :case |
			(case costIn: shared) ifNotNil: [ :cost |
					self assert: cost key <= cost value largest description: [
							'{1} costs {2}' format: {
									case expression.
									cost } ] ] ]
]

{ #category : 'asserting' }
CELComparisonTest >> assertDifferencesAreKnown: cases [

	| differences caseClass |
	caseClass := cases first class.
	differences := caseClass differencesIn: cases.
	self assertEmpty: (caseClass unexplainedKinds flatCollect: [ :kind | differences at: kind ifAbsent: [ #(  ) ] ])
]

{ #category : 'accessing' }
CELComparisonTest >> cases [

	^ CELComparedCase casesIn: (CELRepository fileNamed: 'conformance/cel-go/expressions.jsonl')
]

{ #category : 'asserting' }
CELComparisonTest >> kindsOfDifferencesIn: aString [
	"The text is one line of a file that `differential -messages` writes."

	^ (CELComparedMessageCase differencesIn: { (CELComparedMessageCase fromJSON: aString) }) keys asArray
]

{ #category : 'accessing' }
CELComparisonTest >> messageCases [

	^ CELComparedMessageCase casesIn: (CELRepository fileNamed: 'conformance/cel-go/messages.jsonl')
]

{ #category : 'tests' }
CELComparisonTest >> testCostIsWithinTheEstimate [

	self assertCostIsWithinTheEstimate: self cases
]

{ #category : 'tests' }
CELComparisonTest >> testCostOfMessagesIsWithinTheEstimate [

	self assertCostIsWithinTheEstimate: self messageCases
]

{ #category : 'tests' }
CELComparisonTest >> testEveryDifferenceIsKnown [

	self assertDifferencesAreKnown: self cases
]

{ #category : 'tests' }
CELComparisonTest >> testEveryDifferenceOfMessagesIsKnown [

	self assertDifferencesAreKnown: self messageCases
]

{ #category : 'tests' }
CELComparisonTest >> testMessagesWithoutARequiredFieldAreCompared [
	"An address needs a city. cel-go does not write a message without it, so the command does it."

	| line |
	line := '{"expr":"Address{floor: 1}","container":"shop.legacy","type":{"message_type":"shop.legacy.Address"},"value":{"object_value":{"@type":"type.googleapis.com/shop.legacy.Address"{1}}}}'.
	self assertEmpty: (self kindsOfDifferencesIn: (line copyReplaceAll: '{1}' with: ',"floor":1')).
	self assert: (self kindsOfDifferencesIn: (line copyReplaceAll: '{1}' with: ',"floor":2')) equals: #( 'other value' ).
	self assert: (self kindsOfDifferencesIn: (line copyReplaceAll: '{1}' with: '')) equals: #( 'other value' ).
	self assertEmpty: (self messageCases select: [ :case | case hasOnlyTypeOfValue ])
]

{ #category : 'tests' }
CELComparisonTest >> testSpacesInErrorsOfProtobuf [
	"Protobuf for Go writes a usual space after `proto:`, or one that does not break the line. This depends on the program."

	| line |
	line := '{"expr":"shop.Order{value: dyn(shop.legacy.Address{})}","container":"shop","type":{"message_type":"shop.Order"},"error":"field type conversion error for shop.Order.value value type: proto:{1}required field shop.legacy.Address.city not set"}'.
	{
		Character space.
		Character nbsp } do: [ :space |
		self assertEmpty: (self kindsOfDifferencesIn: (line copyReplaceAll: '{1}' with: space asString)) ]
]
