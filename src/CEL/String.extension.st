Extension { #name : 'String' }

{ #category : '*CEL' }
String >> celPrintOn: aStream [

	aStream nextPut: $".
	self do: [ :character | CELPrinter writeCharacter: character on: aStream ].
	aStream nextPut: $"
]
