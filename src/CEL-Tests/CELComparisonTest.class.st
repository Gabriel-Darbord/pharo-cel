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
