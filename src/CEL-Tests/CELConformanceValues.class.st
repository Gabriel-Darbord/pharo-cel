"
I turn the values and the types of the official suite, which are written as Protobuf writes them in JSON, into those of the library. I also compare values as the suite asks: a not-a-number is equal to itself, and an `int` is not equal to a `double`.
"
Class {
	#name : 'CELConformanceValues',
	#superclass : 'Object',
	#category : 'CEL-Tests-Conformance',
	#package : 'CEL-Tests',
	#tag : 'Conformance'
}

{ #category : 'reading' }
CELConformanceValues class >> abstractTypeFrom: aDictionary [

	| types |
	types := (aDictionary at: 'parameter_types' ifAbsent: [ #(  ) ]) collect: [ :each | self typeFrom: each ].
	^ (aDictionary at: 'name') = 'optional_type'
		  ifTrue: [ CELType optionalOf: types first ]
		  ifFalse: [ CELNullableType named: (aDictionary at: 'name') parameters: types ]
]

{ #category : 'reading' }
CELConformanceValues class >> doubleFrom: aNumberOrString [

	aNumberOrString = 'NaN' ifTrue: [ ^ Float nan ].
	aNumberOrString = 'Infinity' ifTrue: [ ^ Float infinity ].
	aNumberOrString = '-Infinity' ifTrue: [ ^ Float negativeInfinity ].
	^ aNumberOrString asFloat
]

{ #category : 'reading' }
CELConformanceValues class >> dynamicFrom: aValue [
	"In a `google.protobuf.Value` each number is a double."

	aValue isNumber ifTrue: [ ^ aValue asFloat ].
	aValue isDictionary ifTrue: [
			^ CELEntriesMap
				  keys: aValue keys asArray
				  values: (aValue values collect: [ :each | self dynamicFrom: each ] as: Array)
				  ifRepeated: [ self error: 'A key is there twice' ] ].
	aValue isArray ifTrue: [ ^ aValue collect: [ :each | self dynamicFrom: each ] ].
	^ aValue
]

{ #category : 'comparing' }
CELConformanceValues class >> is: aValue sameAs: anotherValue in: aRun [

	| type |
	type := aValue celType.
	type == anotherValue celType ifFalse: [ ^ false ].
	type == CELType double ifTrue: [ ^ aValue = anotherValue or: [ aValue isNaN and: [ anotherValue isNaN ] ] ].
	type == CELType list ifTrue: [
			^ aValue size = anotherValue size and: [
					  (1 to: aValue size) allSatisfy: [ :index |
						  self is: (aValue celElementAt: index in: aRun) sameAs: (anotherValue celElementAt: index in: aRun) in: aRun ] ] ].
	type == CELType map ifTrue: [
			^ aValue size = anotherValue size and: [
					  (aValue keysIn: aRun) allSatisfy: [ :key |
						  self
							  is: (aValue at: key in: aRun ifAbsent: [ nil ])
							  sameAs: (anotherValue at: key in: aRun ifAbsent: [ ^ false ])
							  in: aRun ] ] ].
	^ aValue celEquals: anotherValue in: aRun
]

{ #category : 'reading' }
CELConformanceValues class >> mapFrom: aDictionary [

	| entries |
	entries := aDictionary at: 'entries' ifAbsent: [ #(  ) ].
	^ CELEntriesMap
		  keys: (entries collect: [ :each | self valueFrom: (each at: 'key') ] as: Array)
		  values: (entries collect: [ :each | self valueFrom: (each at: 'value') ] as: Array)
		  ifRepeated: [ self error: 'A key is there twice' ]
]

{ #category : 'reading' }
CELConformanceValues class >> objectFrom: aDictionary [
	"The messages that are values of CEL."

	| name value |
	name := (aDictionary at: '@type') withoutPrefix: 'type.googleapis.com/google.protobuf.'.
	value := aDictionary at: 'value' ifAbsent: [ ^ CELConformanceUnsupported signal: name ].
	name = 'Duration' ifTrue: [ ^ CELDurationFormat read: value ].
	name = 'Timestamp' ifTrue: [ ^ CELTimestampFormat read: value ].
	name = 'Any' ifTrue: [ ^ self objectFrom: value ].
	(#( 'Int32Value' 'Int64Value' ) includes: name) ifTrue: [ ^ value asInteger ].
	(#( 'UInt32Value' 'UInt64Value' ) includes: name) ifTrue: [ ^ CELUnsigned value: value asInteger ].
	(#( 'FloatValue' 'DoubleValue' ) includes: name) ifTrue: [ ^ self doubleFrom: value ].
	name = 'BytesValue' ifTrue: [ ^ value base64Decoded asByteArray ].
	(#( 'BoolValue' 'StringValue' ) includes: name) ifTrue: [ ^ value ].
	(#( 'Value' 'Struct' 'ListValue' ) includes: name) ifTrue: [ ^ self dynamicFrom: value ].
	^ CELConformanceUnsupported signal: name
]

{ #category : 'reading' }
CELConformanceValues class >> primitiveNamed: aName [

	aName = 'INT64' ifTrue: [ ^ CELType int ].
	aName = 'UINT64' ifTrue: [ ^ CELType uint ].
	^ CELType fromString: aName asLowercase
]

{ #category : 'reading' }
CELConformanceValues class >> typeFrom: aDictionary [

	aDictionary keysAndValuesDo: [ :kind :value |
			kind = 'dyn' ifTrue: [ ^ CELType dyn ].
			kind = 'null' ifTrue: [ ^ CELType null ].
			kind = 'primitive' ifTrue: [ ^ self primitiveNamed: value ].
			kind = 'wrapper' ifTrue: [ ^ CELType fromString: (self primitiveNamed: value) name , '_wrapper' ].
			kind = 'well_known' ifTrue: [ ^ CELType fromString: value asLowercase ].
			kind = 'message_type' ifTrue: [ ^ CELType standardNamed: value ifAbsent: [ CELConformanceUnsupported signal: value ] ].
			kind = 'list_type' ifTrue: [ ^ CELType listOf: (self typeFrom: (value at: 'elem_type')) ].
			kind = 'map_type' ifTrue: [
				^ CELType mapFrom: (self typeFrom: (value at: 'key_type')) to: (self typeFrom: (value at: 'value_type')) ].
			kind = 'type' ifTrue: [
				^ value isEmpty
					  ifTrue: [ CELType type ]
					  ifFalse: [ CELType typeOf: (self typeFrom: value) ] ].
			kind = 'type_param' ifTrue: [ ^ CELType parameter: value ].
			kind = 'abstract_type' ifTrue: [ ^ self abstractTypeFrom: value ] ].
	^ CELConformanceUnsupported signal: aDictionary printString
]

{ #category : 'reading' }
CELConformanceValues class >> valueFrom: aDictionary [
	"Answer the value of CEL."

	aDictionary keysAndValuesDo: [ :kind :value |
			kind = 'null_value' ifTrue: [ ^ nil ].
			kind = 'bool_value' ifTrue: [ ^ value ].
			kind = 'string_value' ifTrue: [ ^ value ].
			kind = 'int64_value' ifTrue: [ ^ value asInteger ].
			kind = 'uint64_value' ifTrue: [ ^ CELUnsigned value: value asInteger ].
			kind = 'double_value' ifTrue: [ ^ self doubleFrom: value ].
			kind = 'bytes_value' ifTrue: [ ^ value base64Decoded asByteArray ].
			kind = 'type_value' ifTrue: [ ^ CELType standardNamed: value ifAbsent: [ CELType named: value ] ].
			kind = 'object_value' ifTrue: [ ^ self objectFrom: value ].
			kind = 'list_value' ifTrue: [ ^ (value at: 'values' ifAbsent: [ #(  ) ]) collect: [ :each | self valueFrom: each ] as: Array ].
			kind = 'map_value' ifTrue: [ ^ self mapFrom: value ] ].
	^ CELConformanceUnsupported signal: aDictionary printString
]
