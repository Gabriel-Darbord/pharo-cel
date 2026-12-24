Extension { #name : 'ByteArray' }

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
