Extension { #name : 'Array' }

{ #category : '*CEL' }
Array >> asPharoValueIn: aRun [
	"The lists that a rule makes are arrays, and values of CEL can be in them."

	aRun spend: self size.
	^ self collect: [ :each | each asPharoValueIn: aRun ]
]
