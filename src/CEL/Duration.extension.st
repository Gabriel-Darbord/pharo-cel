Extension { #name : 'Duration' }

{ #category : '*CEL' }
Duration class >> asCELTypeIn: anEnvironment [

	^ CELType duration
]

{ #category : '*CEL' }
Duration >> asCELValueIn: aRun [

	^ self asNanoSeconds abs > CELDurationFormat maximum
		  ifTrue: [ CELFailure overflow: CELType duration ]
		  ifFalse: [ self ]
]

{ #category : '*CEL' }
Duration >> celDescribeWith: aDescriber [

	aDescriber write: (CELDurationFormat textOf: self)
]

{ #category : '*CEL' }
Duration >> celIsZero [

	^ self isZero
]

{ #category : '*CEL' }
Duration >> celJSONIn: aRun [

	^ CELDurationFormat textOf: self
]

{ #category : '*CEL' }
Duration >> celType [

	^ CELType duration
]

{ #category : '*CEL' }
Duration >> celWriteWith: aFormatter [

	"As seconds, in a double."

	aFormatter
		writeDouble: (self asNanoSeconds / 1000000000) asFloat;
		write: 's'
]
