Extension { #name : 'Dictionary' }

{ #category : '*CEL' }
Dictionary class >> asCELTypeIn: anEnvironment [

	^ CELType map
]

{ #category : '*CEL' }
Dictionary >> asCELValueIn: aRun [

	^ CELDictionaryMap on: self
]
