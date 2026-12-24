Extension { #name : 'String' }

{ #category : '*CEL' }
String class >> asCELTypeIn: anEnvironment [

	^ CELType string
]

{ #category : '*CEL' }
String >> asCELTypeIn: anEnvironment [
	"I am a signature such as `map<string, int>`."

	^ CELSignatureReader readType: self types: anEnvironment typeNames
]

{ #category : '*CEL' }
String >> celDescribeWith: aDescriber [

	aDescriber writeText: self
]

{ #category : '*CEL' }
String >> celEquals: aValue in: aRun [

	(aValue celType == CELType string and: [ aValue size = self size ]) ifFalse: [ ^ false ].
	aRun spend: self celReadingCost.
	^ self = aValue
]

{ #category : '*CEL' }
String >> celJSONIn: aRun [

	^ self
]

{ #category : '*CEL' }
String >> celKey [

	^ self
]

{ #category : '*CEL' }
String >> celLiteral [

	^ self copy beReadOnlyObject
]

{ #category : '*CEL' }
String >> celPrintOn: aStream [

	aStream nextPut: $".
	self do: [ :character | CELPrinter writeCharacter: character on: aStream ].
	aStream nextPut: $"
]

{ #category : '*CEL' }
String >> celRangeIn: aRun [
	"A text is no list."

	^ CELFailure kind: #noSuchOverload message: 'A value of the type "string" has no elements'
]

{ #category : '*CEL' }
String >> celReadingCost [

	^ self size // 10
]

{ #category : '*CEL' }
String >> celType [

	^ CELType string
]

{ #category : '*CEL' }
String >> celWriteWith: aFormatter [

	aFormatter write: self
]
