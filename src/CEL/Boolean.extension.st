Extension { #name : 'Boolean' }

{ #category : '*CEL' }
Boolean class >> asCELTypeIn: anEnvironment [

	^ CELType bool
]

{ #category : '*CEL' }
Boolean >> asCELValueIn: aRun [

	^ self
]

{ #category : '*CEL' }
Boolean >> celKey [

	^ self
]

{ #category : '*CEL' }
Boolean >> celPrintOn: aStream [

	self printOn: aStream
]

{ #category : '*CEL' }
Boolean >> celType [

	^ CELType bool
]
