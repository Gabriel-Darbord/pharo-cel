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
CELConformanceValues class >> abstractTypeFrom: aDictionary in: anEnvironment [

	| types |
	types := (aDictionary at: 'parameter_types' ifAbsent: [ #(  ) ]) collect: [ :each | self typeFrom: each in: anEnvironment ].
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
CELConformanceValues class >> is: aField inMessage: aMessage sameAs: anotherMessage in: aRun [
	"A `google.protobuf.Any` without an address has no value."

	| values |
	values := { aMessage. anotherMessage } collect: [ :each | each celFieldAt: aField name in: aRun ].
	values first isCELValue ifFalse: [ ^ values second isCELValue not and: [ values first kind == values second kind ] ].
	^ values second isCELValue and: [ self is: values first sameAs: values second in: aRun ]
]

{ #category : 'comparing' }
CELConformanceValues class >> is: aValue sameAs: anObject in: aRun [
	"The object is what the suite wants, and can be a record. The types must be the same, and NaN is NaN here."

	| type expected |
	type := aValue celType.
	expected := anObject asCELValueIn: aRun.
	type == expected celType ifFalse: [ ^ false ].
	type == CELType double ifTrue: [ ^ aValue = expected or: [ aValue isNaN and: [ expected isNaN ] ] ].
	type == CELType list ifTrue: [
			^ aValue size = expected size and: [
					  (1 to: aValue size) allSatisfy: [ :index |
						  self is: (aValue celElementAt: index in: aRun) sameAs: (expected celElementAt: index in: aRun) in: aRun ] ] ].
	type == CELType map ifTrue: [
			^ aValue size = expected size and: [
					  (aValue keysIn: aRun) allSatisfy: [ :key |
						  self is: (aValue at: key in: aRun ifAbsent: [ nil ]) sameAs: (expected at: key in: aRun ifAbsent: [ ^ false ]) in: aRun ] ] ].
	(type isKindOf: CELProtobufType) ifTrue: [ ^ self isMessage: aValue sameAs: expected in: aRun ].
	^ aValue celEquals: expected in: aRun
]

{ #category : 'comparing' }
CELConformanceValues class >> isMessage: aMessage sameAs: anotherMessage in: aRun [
	"Both have the same type. The same fields must be set, and what a rule reads in them must be the same. JSON has only one word for all numbers of a `google.protobuf.NullValue`, so these fields say nothing."

	aMessage celType orderedFields do: [ :field |
			(field name endsWith: 'null_value') ifFalse: [
					| isSet |
					isSet := aMessage celHasFieldAt: field name in: aRun.
					isSet = (anotherMessage celHasFieldAt: field name in: aRun) ifFalse: [ ^ false ].
					(isSet == false or: [ self is: field inMessage: aMessage sameAs: anotherMessage in: aRun ]) ifFalse: [ ^ false ] ] ].
	^ aMessage unknownFields = anotherMessage unknownFields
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

{ #category : 'private' }
CELConformanceValues class >> messageTypeNamed: aName in: anEnvironment [

	^ CELType
		  standardNamed: aName
		  ifAbsent: [ (anEnvironment messageTypeNamed: aName) ifNil: [ CELConformanceUnsupported signal: aName ] ]
]

{ #category : 'reading' }
CELConformanceValues class >> objectFrom: aDictionary [
	"A message is a CELRecord. The other ones are values of CEL."

	^ CELSchemaFixture all anyFrom: aDictionary
]

{ #category : 'reading' }
CELConformanceValues class >> primitiveNamed: aName [

	aName = 'INT64' ifTrue: [ ^ CELType int ].
	aName = 'UINT64' ifTrue: [ ^ CELType uint ].
	^ CELType fromString: aName asLowercase
]

{ #category : 'reading' }
CELConformanceValues class >> typeFrom: aDictionary in: anEnvironment [
	"The environment knows the messages."

	aDictionary keysAndValuesDo: [ :kind :value |
			kind = 'dyn' ifTrue: [ ^ CELType dyn ].
			kind = 'null' ifTrue: [ ^ CELType null ].
			kind = 'primitive' ifTrue: [ ^ self primitiveNamed: value ].
			kind = 'wrapper' ifTrue: [ ^ CELType fromString: (self primitiveNamed: value) name , '_wrapper' ].
			kind = 'well_known' ifTrue: [ ^ CELType fromString: value asLowercase ].
			kind = 'message_type' ifTrue: [ ^ self messageTypeNamed: value in: anEnvironment ].
			kind = 'list_type' ifTrue: [ ^ CELType listOf: (self typeFrom: (value at: 'elem_type') in: anEnvironment) ].
			kind = 'map_type' ifTrue: [
					^ CELType
						  mapFrom: (self typeFrom: (value at: 'key_type') in: anEnvironment)
						  to: (self typeFrom: (value at: 'value_type') in: anEnvironment) ].
			kind = 'type' ifTrue: [
					^ value isEmpty
						  ifTrue: [ CELType type ]
						  ifFalse: [ CELType typeOf: (self typeFrom: value in: anEnvironment) ] ].
			kind = 'type_param' ifTrue: [ ^ CELType parameter: value ].
			kind = 'abstract_type' ifTrue: [ ^ self abstractTypeFrom: value in: anEnvironment ] ].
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

{ #category : 'reading' }
CELConformanceValues class >> wellKnown: aName from: value [
	"The messages of Protobuf that are another form of a value of CEL. The name has no package."

	aName = 'Duration' ifTrue: [ ^ CELDurationFormat read: value ].
	aName = 'Timestamp' ifTrue: [ ^ CELTimestampFormat read: value ].
	(#( 'Int32Value' 'Int64Value' ) includes: aName) ifTrue: [ ^ value asInteger ].
	(#( 'UInt32Value' 'UInt64Value' ) includes: aName) ifTrue: [ ^ CELUnsigned value: value asInteger ].
	(#( 'FloatValue' 'DoubleValue' ) includes: aName) ifTrue: [ ^ self doubleFrom: value ].
	aName = 'BytesValue' ifTrue: [ ^ value base64Decoded asByteArray ].
	(#( 'BoolValue' 'StringValue' ) includes: aName) ifTrue: [ ^ value ].
	(#( 'Value' 'Struct' 'ListValue' ) includes: aName) ifTrue: [ ^ self dynamicFrom: value ].
	^ CELConformanceUnsupported signal: aName
]
