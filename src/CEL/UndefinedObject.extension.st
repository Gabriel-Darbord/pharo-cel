Extension { #name : 'UndefinedObject' }

{ #category : '*CEL' }
UndefinedObject >> asCELValueIn: aRun [

	^ self
]

{ #category : '*CEL' }
UndefinedObject >> celIsZero [

	^ true
]

{ #category : '*CEL' }
UndefinedObject >> celJSONIn: aRun [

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

{ #category : '*CEL' }
UndefinedObject >> celWriteWith: aFormatter [

	aFormatter write: 'null'
]
