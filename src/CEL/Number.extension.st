Extension { #name : 'Number' }

{ #category : '*CEL' }
Number >> asCELRange [

	^ CELRange exactly: self
]

{ #category : '*CEL' }
Number >> asCELValueIn: aRun [
	"Fractions and scaled decimals are doubles for a rule."

	^ self asFloat
]

{ #category : '*CEL' }
Number >> celEquals: aValue in: aRun [
	"All numbers are on one line, so `1 == 1.0`. An integer is compared with a double as a double, as the official suite asks for `<`, so that two numbers are equal when none is smaller."

	| other |
	other := aValue celNumber ifNil: [ ^ false ].
	self = other ifTrue: [ ^ true ].
	^ self isFloat ~= other isFloat and: [ self asFloat = other asFloat ]
]

{ #category : '*CEL' }
Number >> celIsZero [

	^ self = 0
]

{ #category : '*CEL' }
Number >> celNumber [

	^ self
]
