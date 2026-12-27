"
I am a message of Protobuf that is only another form of a value of CEL: a wrapped number or text, a point in time, a length of time, or JSON. A rule can write such a message, and gets the value.

```smalltalk
CEL evaluate: 'google.protobuf.Int64Value{value: 3} + 4'. ""7""
CEL evaluate: 'google.protobuf.Struct{fields: {""a"": 1}}.a'. ""1.0""
CEL evaluate: 'google.protobuf.Duration{seconds: 60} == duration(""1m"")' ""true""
```

I am not a library for Protobuf. The messages that an application defines are CELProtobufTypes, which an environment makes from a CELProtobufSchema.
"
Class {
	#name : 'CELMessageType',
	#superclass : 'Object',
	#instVars : [
		'name',
		'type',
		'fieldTypes',
		'builder'
	],
	#classVars : [
		'WellKnown'
	],
	#category : 'CEL-Protobuf',
	#package : 'CEL',
	#tag : 'Protobuf'
}

{ #category : 'well-known messages' }
CELMessageType class >> any [
	"Only the environment can know how the bytes are read."

	^ self name: 'Any' fields: #( 'type_url' 'string' 'value' 'bytes' ) do: [ :values :run |
		  (CELAny typeUrl: (values at: 'type_url' ifAbsent: [ '' ]) bytes: (values at: 'value' ifAbsent: [ #[  ] ])) unpackedIn: run ]
]

{ #category : 'private' }
CELMessageType class >> check: aNumber from: aMinimum to: aMaximum [

	^ (aNumber celNumber between: aMinimum and: aMaximum)
		  ifTrue: [ aNumber ]
		  ifFalse: [ self outOfRange: 'value' ]
]

{ #category : 'private' }
CELMessageType class >> durationOf: seconds nanos: nanos [

	nanos abs > 999999999 ifTrue: [ ^ self outOfRange: 'nanos' ].
	seconds * nanos < 0 ifTrue: [
		^ CELFailure kind: #invalidArgument message: 'The fields "seconds" and "nanos" must have the same sign' ].
	^ CELDurationFormat fromNanoseconds: seconds * 1000000000 + nanos
]

{ #category : 'well-known messages' }
CELMessageType class >> jsonMessages [
	"The fields of a Value exclude each other, so the last one counts."

	^ {
		  (self name: 'Struct' fields: #( 'fields' 'map<string, dyn>' ) do: [ :values :run |
				   (values at: 'fields' ifAbsent: [ CELEntriesMap empty ]) celJSONIn: run ]).
		  (self
			   name: 'ListValue'
			   fields: #( 'values' 'list<dyn>' )
			   do: [ :values :run | (values at: 'values' ifAbsent: [ #(  ) ]) celJSONIn: run ]).
		  (self
			   name: 'Value'
			   fields: #( 'null_value' 'int' 'number_value' 'double' 'string_value' 'string' 'bool_value' 'bool' 'struct_value' 'map<string, dyn>'
				   'list_value' 'list<dyn>' )
			   do: [ :values :run |
					   (values isEmpty or: [ values keys last = 'null_value' ])
						   ifTrue: [ nil ]
						   ifFalse: [ values values last celJSONIn: run ] ]) }
]

{ #category : 'instance creation' }
CELMessageType class >> name: aName fields: namesAndTypes do: aBlock [
	"The array has the names of the fields, each before its type. The block gets a dictionary with the fields that are there, and the CELRun, and answers a value or a CELFailure."

	| fieldTypes |
	fieldTypes := Dictionary new.
	namesAndTypes pairsDo: [ :field :type | fieldTypes at: field put: (CELType fromString: type) ].
	^ self new setName: 'google.protobuf.' , aName fieldTypes: fieldTypes builder: aBlock
]

{ #category : 'accessing' }
CELMessageType class >> named: aName [
	"Answer the message with this full name, or nil."

	^ self wellKnown at: aName ifAbsent: [ nil ]
]

{ #category : 'private' }
CELMessageType class >> outOfRange: aName [

	^ CELFailure kind: #overflow message: ('The field "{1}" is out of range' format: { aName })
]

{ #category : 'class initialization' }
CELMessageType class >> reset [
	"I know types, so I must be made again when they are."

	WellKnown := nil
]

{ #category : 'private' }
CELMessageType class >> rounded: aFloat [
	"The message has only 32 bits for the number."

	^ Float fromIEEE32Bit: aFloat asIEEE32BitWord
]

{ #category : 'well-known messages' }
CELMessageType class >> timeMessages [

	^ {
		  (self name: 'Timestamp' fields: #( 'seconds' 'int' 'nanos' 'int' ) do: [ :values |
				   | nanos |
				   nanos := values at: 'nanos' ifAbsent: [ 0 ].
				   (nanos between: 0 and: 999999999)
					   ifTrue: [ CELTimestampFormat fromNanoseconds: (values at: 'seconds' ifAbsent: [ 0 ]) * 1000000000 + nanos ]
					   ifFalse: [ self outOfRange: 'nanos' ] ]).
		  (self name: 'Duration' fields: #( 'seconds' 'int' 'nanos' 'int' ) do: [ :values |
				   self durationOf: (values at: 'seconds' ifAbsent: [ 0 ]) nanos: (values at: 'nanos' ifAbsent: [ 0 ]) ]) }
]

{ #category : 'accessing' }
CELMessageType class >> wellKnown [

	^ WellKnown ifNil: [
			  WellKnown := (self wrappers , self timeMessages , self jsonMessages , { self any } collect: [ :each | each name -> each ]) asDictionary ]
]

{ #category : 'well-known messages' }
CELMessageType class >> wrapper: aName of: aType default: aValue [

	^ self wrapper: aName of: aType default: aValue do: [ :value | value ]
]

{ #category : 'well-known messages' }
CELMessageType class >> wrapper: aName of: aType default: aValue do: aBlock [

	^ self name: aName fields: {
			  'value'.
			  aType } do: [ :values | aBlock value: (values at: 'value' ifAbsent: [ aValue ]) ]
]

{ #category : 'well-known messages' }
CELMessageType class >> wrappers [

	^ {
		  (self wrapper: 'BoolValue' of: 'bool' default: false).
		  (self wrapper: 'BytesValue' of: 'bytes' default: #[  ]).
		  (self wrapper: 'StringValue' of: 'string' default: '').
		  (self wrapper: 'DoubleValue' of: 'double' default: 0.0).
		  (self wrapper: 'FloatValue' of: 'double' default: 0.0 do: [ :value | self rounded: value ]).
		  (self wrapper: 'Int64Value' of: 'int' default: 0).
		  (self wrapper: 'Int32Value' of: 'int' default: 0 do: [ :value | self check: value from: -2147483648 to: 2147483647 ]).
		  (self wrapper: 'UInt64Value' of: 'uint' default: (CELUnsigned value: 0)).
		  (self wrapper: 'UInt32Value' of: 'uint' default: (CELUnsigned value: 0) do: [ :value | self check: value from: 0 to: 4294967295 ]) }
]

{ #category : 'estimating' }
CELMessageType >> costOfField: aName with: aShape [
	"A message that holds JSON reads all of the value. This costs less than to write it as a text."

	^ CELRange from: 0 to: aShape textCost largest
]

{ #category : 'accessing' }
CELMessageType >> name [

	^ name
]

{ #category : 'printing' }
CELMessageType >> printOn: aStream [

	super printOn: aStream.
	aStream << '(' << name << ')'
]

{ #category : 'initialization' }
CELMessageType >> setName: aName fieldTypes: aDictionary builder: aBlock [

	name := aName.
	type := CELType fromString: aName.
	fieldTypes := aDictionary.
	builder := aBlock
]

{ #category : 'estimating' }
CELMessageType >> shapeOfFields: names with: shapes [
	"Answer what is known about the size of my value. That of a wrapper is one of its fields, or empty. JSON is written anew."

	type isWrapper ifTrue: [
		^ shapes inject: (type shapeWith: (CELSizeHints sizes: { ('' -> 0) } asDictionary)) into: [ :shape :each | shape or: each ] ].
	^ (type isDyn or: [ type isList or: [ type isMap ] ])
		  ifTrue: [ CELUnknownShape new ]
		  ifFalse: [ CELSingleShape new ]
]

{ #category : 'accessing' }
CELMessageType >> type [
	"The type of the value that I stand for."

	^ type
]

{ #category : 'accessing' }
CELMessageType >> typeOfField: aName [
	"Answer the type of a field, or nil if I have no such field."

	^ fieldTypes at: aName ifAbsent: [ nil ]
]

{ #category : 'evaluating' }
CELMessageType >> valueOfField: aName for: aValue in: aRun [
	"The value waits until all fields are there."

	^ aValue
]

{ #category : 'evaluating' }
CELMessageType >> valueWith: aDictionary in: aRun [
	"Answer the value for these fields, or a CELFailure. The dictionary keeps the order in which the fields were written."

	aDictionary keysAndValuesDo: [ :field :value |
			| fieldType |
			fieldType := self typeOfField: field.
			fieldType ifNil: [ ^ CELFailure noField: field inMessage: name ].
			(fieldType accepts: value celType) ifFalse: [
				^ CELFailure typeOf: ('The field "{1}"' format: { field }) is: value celType not: fieldType ] ].
	^ builder cull: aDictionary cull: aRun
]
