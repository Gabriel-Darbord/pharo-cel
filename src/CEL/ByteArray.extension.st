Extension { #name : 'ByteArray' }

{ #category : '*CEL' }
ByteArray class >> asCELTypeIn: anEnvironment [

	^ CELType bytes
]

{ #category : '*CEL' }
ByteArray >> celDescribeWith: aDescriber [

	aDescriber write: self size printString , ' bytes'
]

{ #category : '*CEL' }
ByteArray >> celEquals: aValue in: aRun [

	(aValue celType == CELType bytes and: [ aValue size = self size ]) ifFalse: [ ^ false ].
	aRun spend: self celReadingCost.
	^ self = aValue
]

{ #category : '*CEL' }
ByteArray >> celJSONIn: aRun [

	aRun spend: self celReadingCost.
	^ self base64Encoded
]

{ #category : '*CEL' }
ByteArray >> celLiteral [

	^ self copy beReadOnlyObject
]

{ #category : '*CEL' }
ByteArray >> celPrintOn: aStream [

	aStream << 'b"'.
	self do: [ :byte |
			| character |
			character := Character value: byte.
			((byte between: 32 and: 126) and: [ character ~= $" and: [ character ~= $\ ] ])
				ifTrue: [ aStream nextPut: character ]
				ifFalse: [ aStream << '\x' << (byte printPaddedWith: $0 to: 2 base: 16) ] ].
	aStream nextPut: $"
]

{ #category : '*CEL' }
ByteArray >> celRangeIn: aRun [

	^ CELFailure kind: #noSuchOverload message: 'A value of the type "bytes" has no elements'
]

{ #category : '*CEL' }
ByteArray >> celReadingCost [

	^ self size // 10
]

{ #category : '*CEL' }
ByteArray >> celType [

	^ CELType bytes
]

{ #category : '*CEL' }
ByteArray >> celWriteWith: aFormatter [

	aFormatter write: (CELUTF8 decodeReplacing: self)
]
