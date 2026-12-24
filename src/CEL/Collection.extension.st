Extension { #name : 'Collection' }

{ #category : '*CEL' }
Collection >> asCELValueIn: aRun [
	"A collection without an order, such as a set, is a list for a rule."

	aRun spend: self size.
	^ self asArray
]
