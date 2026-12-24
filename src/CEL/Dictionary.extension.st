Extension { #name : 'Dictionary' }

{ #category : '*CEL' }
Dictionary >> asCELValueIn: aRun [

	^ CELDictionaryMap on: self
]
