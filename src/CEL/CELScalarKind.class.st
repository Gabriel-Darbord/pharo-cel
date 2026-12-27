"
I am a scalar type of Protobuf. A rule knows fewer types: `int32`, `sint64` and four others are all `int` there. I check that a number fits into the bits that Protobuf has for it.
```smalltalk
environment := CELEnvironment new schema: CELProtobufSchema new.
run := environment runWith: Dictionary new.
kind := environment messageKindNamed: 'float'.
kind type. ""double""
kind valueFromRule: 0.1 named: 'The field' in: run. ""0.10000000149011612""
(kind valueFromRule: 1 named: 'The field' in: run) kind ""#typeMismatch""
```
"
Class {
	#name : 'CELScalarKind',
	#superclass : 'CELFieldKind',
	#instVars : [
		'name',
		'default',
		'checkBlock',
		'jsonBlock'
	],
	#category : 'CEL-Protobuf',
	#package : 'CEL',
	#tag : 'Protobuf'
}

{ #category : 'accessing' }
CELScalarKind class >> all [
	"The scalar types of Protobuf. In JSON an integer of 64 bits is a text, because a number of JSON has not enough digits."

	^ {
		  (self integer: 'int32' from: -2147483648 to: 2147483647).
		  (self integer: 'sint32' from: -2147483648 to: 2147483647).
		  (self integer: 'sfixed32' from: -2147483648 to: 2147483647).
		  (self unsigned: 'uint32' to: 4294967295).
		  (self unsigned: 'fixed32' to: 4294967295).
		  (self largeInteger: 'int64' type: CELType int default: 0).
		  (self largeInteger: 'sint64' type: CELType int default: 0).
		  (self largeInteger: 'sfixed64' type: CELType int default: 0).
		  (self largeInteger: 'uint64' type: CELType uint default: (CELUnsigned value: 0)).
		  (self largeInteger: 'fixed64' type: CELType uint default: (CELUnsigned value: 0)).
		  (self new
			   setName: 'double'
			   type: CELType double
			   default: 0.0
			   check: [ :value | value ]
			   json: [ :value :run | self jsonForFloat: value ]).
		  (self new
			   setName: 'float'
			   type: CELType double
			   default: 0.0
			   check: [ :value | self rounded: value ]
			   json: [ :value :run | self jsonForFloat: (self shortest: value) ]).
		  (self simple: 'bool' type: CELType bool default: false).
		  (self simple: 'string' type: CELType string default: '').
		  (self simple: 'bytes' type: CELType bytes default: #[  ]) }
]

{ #category : 'instance creation' }
CELScalarKind class >> integer: aName from: aMinimum to: aMaximum [

	^ self new
		  setName: aName
		  type: CELType int
		  default: 0
		  check: [ :value | (value between: aMinimum and: aMaximum) ifTrue: [ value ] ]
		  json: [ :value :run | value asFloat ]
]

{ #category : 'private' }
CELScalarKind class >> jsonForFloat: aFloat [

	aFloat isNaN ifTrue: [ ^ 'NaN' ].
	aFloat isInfinite ifTrue: [
			^ aFloat > 0
				  ifTrue: [ 'Infinity' ]
				  ifFalse: [ '-Infinity' ] ].
	^ aFloat
]

{ #category : 'instance creation' }
CELScalarKind class >> largeInteger: aName type: aType default: aValue [

	^ self new
		  setName: aName
		  type: aType
		  default: aValue
		  check: [ :value | value ]
		  json: [ :value :run | value asInteger printString ]
]

{ #category : 'private' }
CELScalarKind class >> rounded: aFloat [
	"Protobuf has only 32 bits for the number."

	^ Float fromIEEE32Bit: aFloat asIEEE32BitWord
]

{ #category : 'private' }
CELScalarKind class >> shortest: aFloat [
	"Answer the number with the fewest digits that stands for the same number of 32 bits: 0.1 and not 0.10000000149011612."

	| fraction exponent |
	(aFloat isFinite not or: [ aFloat = 0.0 ]) ifTrue: [ ^ aFloat ].
	fraction := aFloat asTrueFraction.
	exponent := (aFloat abs log: 10) floor.
	1 to: 9 do: [ :digits |
			| unit candidate |
			unit := 10 raisedTo: exponent - digits + 1.
			candidate := ((fraction / unit) rounded * unit) asFloat.
			(self rounded: candidate) = aFloat ifTrue: [ ^ candidate ] ].
	^ aFloat
]

{ #category : 'instance creation' }
CELScalarKind class >> simple: aName type: aType default: aValue [

	^ self new
		  setName: aName
		  type: aType
		  default: aValue
		  check: [ :value | value ]
		  json: [ :value :run | value celJSONIn: run ]
]

{ #category : 'instance creation' }
CELScalarKind class >> unsigned: aName to: aMaximum [

	^ self new
		  setName: aName
		  type: CELType uint
		  default: (CELUnsigned value: 0)
		  check: [ :value | value value <= aMaximum ifTrue: [ value ] ]
		  json: [ :value :run | value value asFloat ]
]

{ #category : 'testing' }
CELScalarKind >> canBeKey [

	^ type ~~ CELType double and: [ type ~~ CELType bytes ]
]

{ #category : 'converting' }
CELScalarKind >> checked: aValue named: aLabel [
	"The type fits, but Protobuf can have fewer bits for the number."

	^ (checkBlock value: aValue) ifNil: [
			  CELFailure kind: #overflow message: ('{1} is out of range for the type "{2}"' format: {
						   aLabel.
						   name }) ]
]

{ #category : 'accessing' }
CELScalarKind >> default [

	^ default
]

{ #category : 'testing' }
CELScalarKind >> hasPresence [

	^ false
]

{ #category : 'testing' }
CELScalarKind >> isDefault: aValue [
	"A negative zero is not the default of a double, although it is equal to it."

	^ aValue = default and: [ type ~~ CELType double or: [ aValue signBit = 0 ] ]
]

{ #category : 'converting' }
CELScalarKind >> jsonFor: aValue in: aRun [

	^ jsonBlock value: aValue value: aRun
]

{ #category : 'accessing' }
CELScalarKind >> name [

	^ name
]

{ #category : 'initialization' }
CELScalarKind >> setName: aString type: aType default: aValue check: aBlock json: anotherBlock [

	name := aString.
	type := aType.
	default := aValue.
	checkBlock := aBlock.
	jsonBlock := anotherBlock
]

{ #category : 'estimating' }
CELScalarKind >> shapeOfDefault [

	^ CELShape ofLiteral: default
]

{ #category : 'converting' }
CELScalarKind >> valueFromProgram: anObject named: aLabel in: aRun [

	| value |
	value := type valueOf: anObject named: aLabel in: aRun.
	^ value isCELValue
		  ifTrue: [ self checked: value named: aLabel ]
		  ifFalse: [ value ]
]

{ #category : 'converting' }
CELScalarKind >> valueFromRule: aValue named: aLabel in: aRun [
	"The type must be the right one. No number is converted to another type."

	^ (type accepts: aValue celType)
		  ifTrue: [ self checked: aValue named: aLabel ]
		  ifFalse: [ self mismatch: aValue named: aLabel ]
]
