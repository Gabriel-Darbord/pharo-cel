Extension { #name : 'Float' }

{ #category : '*CEL' }
Float >> celPrintOn: aStream [
	"A double without a fraction needs one, or it would be read as an `int`. The values that are no number have no literal."

	| text |
	text := CELDoubleFormat textOf: self.
	(self isNaN or: [ self isInfinite ]) ifTrue: [ ^ aStream << 'double("' << text << '")' ].
	aStream << text.
	(text anySatisfy: [ :character | character = $. or: [ character = $e ] ]) ifFalse: [ aStream << '.0' ]
]
