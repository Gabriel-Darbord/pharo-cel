Extension { #name : 'SmallDictionary' }

{ #category : '*CEL' }
SmallDictionary >> asCELValueIn: aRun [

	^ CELDictionaryMap on: self
]
