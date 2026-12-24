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

{ #category : 'running' }
CELComparisonTest >> cases [

	^ CELComparedCase casesIn: (CELRepository fileNamed: 'conformance/cel-go/expressions.jsonl')
]

{ #category : 'tests' }
CELComparisonTest >> testCostIsWithinTheEstimate [

	| shared |
	shared := CELComparedCase sharedEnvironment.
	self cases do: [ :case |
			(case costIn: shared) ifNotNil: [ :cost |
				self assert: cost key <= cost value largest description: [ case expression , ' costs ' , cost printString ] ] ]
]

{ #category : 'tests' }
CELComparisonTest >> testEveryDifferenceIsKnown [

	| differences |
	differences := CELComparedCase differencesIn: self cases.
	self assertEmpty: (CELComparedCase unexplainedKinds flatCollect: [ :kind | differences at: kind ifAbsent: [ #(  ) ] ])
]
