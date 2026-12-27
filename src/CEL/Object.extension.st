Extension { #name : 'Object' }

{ #category : '*CEL' }
Object >> asCELAnyIn: aRun [
	"Answer a CELAny with what a rule sees of me, or a CELFailure."

	| value |
	value := self asCELValueIn: aRun.
	^ value isCELValue
		  ifTrue: [ value celPackedIn: aRun ]
		  ifFalse: [ value ]
]

{ #category : '*CEL' }
Object >> asCELUnsignedValueIn: aRun [
	"Answer my value where an unsigned integer is declared. Only integers differ from their usual value."

	^ self asCELValueIn: aRun
]

{ #category : '*CEL' }
Object >> asCELValueIn: aRun [
	"Answer what a rule sees of me. A rule never gets an object of the program itself, only a CELObject that stands for it."

	^ aRun standInFor: self
]

{ #category : '*CEL' }
Object >> asPharoValueIn: aRun [
	"Answer what the program sees of a value that a rule made."

	^ self
]

{ #category : '*CEL' }
Object >> celDescribeWith: aDescriber [
	"Write me for somebody who reads why a rule gave its result."

	aDescriber writeLiteral: self
]

{ #category : '*CEL' }
Object >> celEquals: aValue in: aRun [

	^ self celType == aValue celType and: [ self = aValue ]
]

{ #category : '*CEL' }
Object >> celFieldAt: aName in: aRun [

	^ CELFailure noFieldsIn: self celType
]

{ #category : '*CEL' }
Object >> celHasFieldAt: aName in: aRun [

	^ CELFailure noFieldsIn: self celType
]

{ #category : '*CEL' }
Object >> celIsZero [
	"Whether I am the value that stands for nothing, such as 0 or an empty text. See `optional.ofNonZeroValue`."

	^ false
]

{ #category : '*CEL' }
Object >> celIsZeroIn: aRun [
	"As #celIsZero, for a value that must be read to know it."

	^ self celIsZero
]

{ #category : '*CEL' }
Object >> celJSONIn: aRun [
	"Answer me as a value of JSON, for the messages of Protobuf that hold JSON. Most objects have no such form."

	^ CELFailure kind: #typeMismatch message: ('The type "{1}" has no form in JSON' format: { self celType runtimeName })
]

{ #category : '*CEL' }
Object >> celKey [
	"Answer me in the form that the keys of a map have, or nil if I cannot be a key."

	^ nil
]

{ #category : '*CEL' }
Object >> celLiteral [
	"Answer me as a value that a rule can have in its text. Nobody can change it, because every evaluation answers the same one."

	^ self
]

{ #category : '*CEL' }
Object >> celNumber [
	"Answer a number of Pharo if I am a number for a rule, or nil."

	^ nil
]

{ #category : '*CEL' }
Object >> celOptionalFieldAt: aName in: aRun [

	^ CELFailure noFieldsIn: self celType
]

{ #category : '*CEL' }
Object >> celPackedIn: aRun [
	"Answer a CELAny that holds me, or a CELFailure. I am a value of CEL."

	^ CELAny packing: self in: aRun
]

{ #category : '*CEL' }
Object >> celPharoValue [
	"The result of a rule: the errors of rules signal an exception here."

	^ self
]

{ #category : '*CEL' }
Object >> celRangeIn: aRun [
	"Answer the list of what a macro such as `all` goes over: my elements, or my keys."

	^ CELFailure kind: #noSuchOverload message: ('A value of the type "{1}" has no elements' format: { self celType runtimeName })
]

{ #category : '*CEL' }
Object >> celReadingCost [
	"What it costs to read all of me once, as a key or to compare me. Only texts and bytes are long."

	^ 0
]

{ #category : '*CEL' }
Object >> celSize [
	"The number of parts of me that an operation can have to look at."

	^ 1
]

{ #category : '*CEL' }
Object >> celType [

	^ CELType opaque
]

{ #category : '*CEL' }
Object >> celWriteWith: aFormatter [
	"Write the text that the conversion `%s` makes of me."

	aFormatter conversion: $s cannotTake: self
]

{ #category : '*CEL' }
Object >> isCELValue [
	"Errors and unknown values are not: see CELNoValue."

	^ true
]
