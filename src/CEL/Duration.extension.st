Extension { #name : 'Duration' }

{ #category : '*CEL' }
Duration >> asCELValueIn: aRun [

	^ self asNanoSeconds abs > CELDurationFormat maximum
		  ifTrue: [ CELFailure overflow: CELType duration ]
		  ifFalse: [ self ]
]

{ #category : '*CEL' }
Duration >> celType [

	^ CELType duration
]
