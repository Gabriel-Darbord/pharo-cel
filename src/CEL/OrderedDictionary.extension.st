Extension { #name : 'OrderedDictionary' }

{ #category : '*CEL' }
OrderedDictionary >> asCELValueIn: aRun [

	^ CELDictionaryMap on: self
]
