Extension { #name : 'Float' }

{ #category : '*CEL' }
Float class >> asCELTypeIn: anEnvironment [

	^ CELType double
]

{ #category : '*CEL' }
Float >> asCELValueIn: aRun [

	^ self
]

{ #category : '*CEL' }
Float >> celJSONIn: aRun [

	^ self
]

{ #category : '*CEL' }
Float >> celKey [
	"The key 1.0 is the key 1."

	self isFinite ifFalse: [ ^ nil ].
	^ self fractionPart = 0.0
		  ifTrue: [ self asInteger ]
		  ifFalse: [ self ]
]

{ #category : '*CEL' }
Float >> celPrintOn: aStream [
	"A double without a fraction needs one, or it would be read as an `int`. The values that are no number have no literal."

	| text |
	text := CELDoubleFormat textOf: self.
	(self isNaN or: [ self isInfinite ]) ifTrue: [ ^ aStream << 'double("' << text << '")' ].
	aStream << text.
	(text anySatisfy: [ :character | character = $. or: [ character = $e ] ]) ifFalse: [ aStream << '.0' ]
]

{ #category : '*CEL' }
Float >> celType [

	^ CELType double
]

{ #category : '*CEL' }
Float >> celWriteWith: aFormatter [

	aFormatter writeDouble: self
]
