Extension { #name : 'UndefinedObject' }

{ #category : '*CEL' }
UndefinedObject >> asCELValueIn: aRun [

	^ self
]

{ #category : '*CEL' }
UndefinedObject >> celPrintOn: aStream [

	aStream << 'null'
]

{ #category : '*CEL' }
UndefinedObject >> celType [

	^ CELType null
]
