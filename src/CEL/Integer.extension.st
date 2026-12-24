Extension { #name : 'Integer' }

{ #category : '*CEL' }
Integer class >> asCELTypeIn: anEnvironment [

	^ CELType int
]

{ #category : '*CEL' }
Integer >> asCELValueIn: aRun [

	^ self checkedAsCELInt
]

{ #category : '*CEL' }
Integer >> celKey [

	^ self
]

{ #category : '*CEL' }
Integer >> celPrintOn: aStream [

	self printOn: aStream
]

{ #category : '*CEL' }
Integer >> celType [

	^ CELType int
]

{ #category : '*CEL' }
Integer >> celWriteWith: aFormatter [

	aFormatter write: self printString
]

{ #category : '*CEL' }
Integer >> checkedAsCELInt [
	"Answer me, or a failure if 64 bits are not enough for me."

	^ (self between: -16r8000000000000000 and: 16r7FFFFFFFFFFFFFFF)
		  ifTrue: [ self ]
		  ifFalse: [ CELFailure overflow: CELType int ]
]

{ #category : '*CEL' }
Integer >> checkedAsCELUint [

	^ (CELUnsigned includes: self)
		  ifTrue: [ CELUnsigned value: self ]
		  ifFalse: [ CELFailure overflow: CELType uint ]
]
