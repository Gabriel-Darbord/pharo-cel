"
I am a type of CEL. I have a name and, for some of them, parameters: `list<int>` is the type `list` with the parameter `int`.

```smalltalk
CELType int. ""int""
(CELType listOf: CELType string) printString. ""'list<string>'""
CELType fromString: 'map<string,list<int>>'. ""map<string,list<int>>""
```

I am also a value: `type(1)` answers `int`. As values, two types are equal when they have the same name, whatever their parameters are, because a list does not know the type of its elements while a rule runs.

I am immutable. My size is the number of types I am made of, and the type checker has a limit for it.
"
Class {
	#name : 'CELType',
	#superclass : 'Object',
	#instVars : [
		'name',
		'parameters',
		'size',
		'hasTypeParameters',
		'hasPartsToConvert'
	],
	#classVars : [
		'Any',
		'Bool',
		'Bytes',
		'Double',
		'DurationType',
		'Dyn',
		'ErrorType',
		'Int',
		'List',
		'Map',
		'Null',
		'Opaque',
		'Optional',
		'Standard',
		'StringType',
		'Timestamp',
		'Type',
		'Uint'
	],
	#category : 'CEL-Types',
	#package : 'CEL',
	#tag : 'Types'
}

{ #category : 'accessing' }
CELType class >> any [

	^ Any
]

{ #category : 'accessing' }
CELType class >> bool [

	^ Bool
]

{ #category : 'accessing' }
CELType class >> bytes [

	^ Bytes
]

{ #category : 'accessing' }
CELType class >> double [

	^ Double
]

{ #category : 'accessing' }
CELType class >> duration [

	^ DurationType
]

{ #category : 'accessing' }
CELType class >> dyn [

	^ Dyn
]

{ #category : 'accessing' }
CELType class >> error [

	^ ErrorType
]

{ #category : 'instance creation' }
CELType class >> fromString: aString [
	"Read the signature of one of the types that every rule knows."

	^ CELSignatureReader readType: aString
]

{ #category : 'class initialization' }
CELType class >> initialize [
	"The names on the left are those of a signature. The names of Protobuf are other names for the same types."

	Standard := Dictionary new.
	Bool := self standard: #( 'bool' ).
	Int := self standard: #( 'int' ).
	Uint := self standard: #( 'uint' ).
	Double := self standard: #( 'double' ).
	StringType := self standard: #( 'string' ).
	Bytes := self standard: #( 'bytes' ).
	Dyn := CELDynamicType standard: #( 'dyn' 'google.protobuf.Value' ).
	Any := CELDynamicType standard: #( 'any' 'google.protobuf.Any' ).
	Null := self standard: #( 'null' 'null_type' 'google.protobuf.NullValue' ).
	Timestamp := CELNullableType standard: #( 'timestamp' 'google.protobuf.Timestamp' ).
	DurationType := CELNullableType standard: #( 'duration' 'google.protobuf.Duration' ).
	ErrorType := CELErrorType named: 'error'.
	Opaque := CELNullableType named: 'opaque'.
	List := self listOf: Dyn.
	Map := self mapFrom: Dyn to: Dyn.
	Type := self named: 'type'.
	Optional := self optionalOf: Dyn.
	Standard at: 'google.protobuf.ListValue' put: List.
	Standard at: 'google.protobuf.Struct' put: (self mapFrom: StringType to: Dyn).
	CELWrapperType
		standard: #( 'BoolValue' ) of: Bool;
		standard: #( 'BytesValue' ) of: Bytes;
		standard: #( 'DoubleValue' 'FloatValue' ) of: Double;
		standard: #( 'Int64Value' 'Int32Value' ) of: Int;
		standard: #( 'StringValue' ) of: StringType;
		standard: #( 'UInt64Value' 'UInt32Value' ) of: Uint.
	"These remember the types that were there before."
	CELLibrary reset.
	CELMessageType reset.
	CELEnvironment forgetTypeConstants
]

{ #category : 'accessing' }
CELType class >> int [

	^ Int
]

{ #category : 'accessing' }
CELType class >> list [

	^ List
]

{ #category : 'instance creation' }
CELType class >> listOf: aType [

	^ CELType named: 'list' parameters: { aType }
]

{ #category : 'accessing' }
CELType class >> map [

	^ Map
]

{ #category : 'instance creation' }
CELType class >> mapFrom: aKeyType to: aValueType [

	^ CELType named: 'map' parameters: {
			  aKeyType.
			  aValueType }
]

{ #category : 'instance creation' }
CELType class >> named: aString [

	^ self named: aString parameters: #(  )
]

{ #category : 'instance creation' }
CELType class >> named: aString parameters: types [

	^ self basicNew setName: aString parameters: types
]

{ #category : 'accessing' }
CELType class >> null [

	^ Null
]

{ #category : 'accessing' }
CELType class >> opaque [
	"The type of an object whose class was not declared."

	^ Opaque
]

{ #category : 'accessing' }
CELType class >> optional [

	^ Optional
]

{ #category : 'instance creation' }
CELType class >> optionalOf: aType [

	^ CELNullableType named: 'optional_type' parameters: { aType }
]

{ #category : 'instance creation' }
CELType class >> parameter: aString [

	^ CELTypeParameter named: aString
]

{ #category : 'private' }
CELType class >> standard: names [
	"Answer a new type that all these names stand for. The first one is its own."

	| type |
	type := self named: names first.
	names do: [ :name | Standard at: name put: type ].
	^ type
]

{ #category : 'instance creation' }
CELType class >> standardNamed: aString ifAbsent: aBlock [

	^ Standard at: aString ifAbsent: aBlock
]

{ #category : 'accessing' }
CELType class >> string [

	^ StringType
]

{ #category : 'accessing' }
CELType class >> timestamp [

	^ Timestamp
]

{ #category : 'accessing' }
CELType class >> type [

	^ Type
]

{ #category : 'instance creation' }
CELType class >> typeOf: aType [
	"The type of the type itself, as in `type(x)`."

	aType isDyn ifTrue: [ ^ Type ].
	^ CELType named: 'type' parameters: { aType }
]

{ #category : 'accessing' }
CELType class >> uint [

	^ Uint
]

{ #category : 'comparing' }
CELType >> = anObject [
	"I am equal to a type with the same name and the same parameters. In a rule, the name decides alone: see #celEquals:in:."

	self == anObject ifTrue: [ ^ true ].
	^ self class = anObject class and: [ name == anObject name and: [ parameters = anObject parameters ] ]
]

{ #category : 'testing' }
CELType >> accepts: aType [
	"Whether a value of this type, as seen while a rule runs, can be an argument where I am declared."

	^ name == aType name
]

{ #category : 'converting' }
CELType >> asCELTypeIn: anEnvironment [

	^ self
]

{ #category : 'values' }
CELType >> asCELValueIn: aRun [

	^ self
]

{ #category : 'values' }
CELType >> celEquals: aValue in: aRun [

	^ aValue celType == Type and: [ aValue runtimeName = self runtimeName ]
]

{ #category : 'values' }
CELType >> celPrintOn: aStream [

	aStream << self runtimeName
]

{ #category : 'values' }
CELType >> celType [

	^ Type
]

{ #category : 'values' }
CELType >> celWriteWith: aFormatter [

	aFormatter write: self runtimeName
]

{ #category : 'values' }
CELType >> convertMap: aMap named: aName in: aRun [

	| keys values |
	keys := aMap keysIn: aRun.
	aRun spend: keys size.
	values := keys collect: [ :key |
		          self last partFrom: (aMap at: key in: aRun ifAbsent: [ CELFailure noSuchKey ]) named: aName in: aRun ].
	^ CELEntriesMap
		  keys: (keys collect: [ :key | aRun require: (self first valueOf: key named: aName in: aRun) ])
		  values: values
		  ifRepeated: [ CELFailure kind: #repeatedKey message: 'A key is in the map twice' ]
]

{ #category : 'values' }
CELType >> convertPartsOf: aValue named: aName in: aRun [

	self isList ifTrue: [
			aRun spend: aValue size.
			^ (1 to: aValue size) collect: [ :index | self first partFrom: (aValue at: index) named: aName in: aRun ] ].
	self isMap ifTrue: [ ^ self convertMap: aValue named: aName in: aRun ].
	self isOptional ifTrue: [
		^ aValue ifPresent: [ :value | CELOptional with: (self first partFrom: value named: aName in: aRun) ] ifNone: [ aValue ] ].
	^ aValue
]

{ #category : 'accessing' }
CELType >> fields [
	"What a rule can read of my values with a dot, as CELFields. Only the objects of the program have some that are known."

	^ #(  )
]

{ #category : 'accessing' }
CELType >> first [

	^ parameters first
]

{ #category : 'objects' }
CELType >> hasField: aName of: anObject in: aRun [

	^ CELFailure noFieldsIn: self
]

{ #category : 'values' }
CELType >> hasPartsToConvert [
	"Pharo has one kind of whole numbers, so a list of unsigned numbers is a list of integers in the program. A CELAny is converted only once in this way, and not each time that a rule reads the element."

	^ hasPartsToConvert ifNil: [
		  hasPartsToConvert := parameters anySatisfy: [ :type | type isConvertedInside or: [ type hasPartsToConvert ] ] ]
]

{ #category : 'testing' }
CELType >> hasTypeParameters [

	^ hasTypeParameters
]

{ #category : 'comparing' }
CELType >> hash [

	^ name hash bitXor: parameters size
]

{ #category : 'converting' }
CELType >> isConvertedInside [
	"Whether my values must be converted when they are inside of a list, a map or an optional value of the program."

	^ self == Uint or: [ self == Double or: [ self == Any ] ]
]

{ #category : 'testing' }
CELType >> isDyn [

	^ false
]

{ #category : 'testing' }
CELType >> isDynOrError [

	^ self isDyn or: [ self isError ]
]

{ #category : 'testing' }
CELType >> isError [

	^ false
]

{ #category : 'testing' }
CELType >> isList [

	^ name == #list
]

{ #category : 'testing' }
CELType >> isMap [

	^ name == #map
]

{ #category : 'testing' }
CELType >> isMessageWithFields [
	"Whether my values are objects with fields in the JSON of Protobuf."

	^ false
]

{ #category : 'testing' }
CELType >> isNull [

	^ self == Null
]

{ #category : 'testing' }
CELType >> isNullable [
	"Whether a variable of this type can hold null."

	^ self == Null
]

{ #category : 'testing' }
CELType >> isObject [
	"Whether a rule can read fields of my values."

	^ false
]

{ #category : 'testing' }
CELType >> isOptional [

	^ name == #optional_type
]

{ #category : 'testing' }
CELType >> isType [

	^ name == #type
]

{ #category : 'testing' }
CELType >> isTypeParameter [

	^ false
]

{ #category : 'testing' }
CELType >> isTypeVariable [

	^ false
]

{ #category : 'testing' }
CELType >> isWrapper [

	^ false
]

{ #category : 'accessing' }
CELType >> last [

	^ parameters last
]

{ #category : 'values' }
CELType >> mismatch: aValue named: aName [

	^ CELFailure typeOf: aName is: aValue celType not: self
]

{ #category : 'accessing' }
CELType >> name [

	^ name
]

{ #category : 'objects' }
CELType >> optionalField: aName of: anObject in: aRun [

	^ CELFailure noFieldsIn: self
]

{ #category : 'accessing' }
CELType >> parameters [

	^ parameters
]

{ #category : 'converting' }
CELType >> partFrom: anObject named: aName in: aRun [
	"Answer the value for something inside of a list, a map or an optional value. A CELAny that nobody can read is an error only for a rule that reads it, so the CELFailure stays in its place."

	| value |
	value := self valueOf: anObject named: aName in: aRun.
	^ self == Any
		  ifTrue: [ value ]
		  ifFalse: [ aRun require: value ]
]

{ #category : 'printing' }
CELType >> printOn: aStream [

	aStream << name.
	parameters ifEmpty: [ ^ self ].
	aStream << '<'.
	parameters do: [ :type | aStream print: type ] separatedBy: [ aStream << ',' ].
	aStream << '>'
]

{ #category : 'accessing' }
CELType >> runtimeName [
	"The name that a rule sees, for example in `type(x)`."

	self == Timestamp ifTrue: [ ^ 'google.protobuf.Timestamp' ].
	self == DurationType ifTrue: [ ^ 'google.protobuf.Duration' ].
	self == Null ifTrue: [ ^ 'null_type' ].
	^ name
]

{ #category : 'initialization' }
CELType >> setName: aString parameters: types [

	name := aString asSymbol.
	parameters := types asArray.
	size := parameters inject: 1 into: [ :sum :type | sum + type size ].
	hasTypeParameters := parameters anySatisfy: [ :type | type hasTypeParameters ]
]

{ #category : 'estimating' }
CELType >> shapeWith: aHints [
	"Answer what is known about the size of my values."

	self isList ifTrue: [ ^ CELListShape size: aHints size elements: (self first shapeWith: (aHints child: '@items')) ].
	self isMap ifTrue: [
			^ (CELDeclaredMapShape
				   size: aHints size
				   keys: (self first shapeWith: (aHints child: '@keys'))
				   elements: (self last shapeWith: (aHints child: '@values')))
				  valueType: self last hints: aHints ].
	self isOptional ifTrue: [ ^ CELOptionalShape value: (self first shapeWith: aHints) ].
	(self == StringType or: [ self == Bytes ]) ifTrue: [ ^ CELTextShape size: aHints size ].
	^ CELSingleShape new
]

{ #category : 'accessing' }
CELType >> size [

	^ size
]

{ #category : 'values' }
CELType >> standInFor: anObject [
	"Answer what a rule gets in the place of an object of the program that is one of me."

	^ CELObject on: anObject type: self
]

{ #category : 'evaluating' }
CELType >> stepForField: aName [
	"Answer the step that reads the field of a value that the type checker found to be one of me."

	^ CELFieldStep new
		  field: aName;
		  yourself
]

{ #category : 'converting' }
CELType >> unwrapped [
	"The type of my values that are not null."

	^ self
]

{ #category : 'values' }
CELType >> valueOf: anObject named: aName in: aRun [
	"Answer the value of CEL for an object of the program that is declared as one of me, or a failure if it is something else."

	| value |
	value := self == Uint
		         ifTrue: [ anObject asCELUnsignedValueIn: aRun ]
		         ifFalse: [ anObject asCELValueIn: aRun ].
	value isCELValue ifFalse: [ ^ value ].
	(self accepts: value celType) ifTrue: [
			^ self hasPartsToConvert
				  ifTrue: [ self convertPartsOf: value named: aName in: aRun ]
				  ifFalse: [ value ] ].
	(value isNil and: [ self isNullable ]) ifTrue: [ ^ nil ].
	self == Double ifTrue: [ value celNumber ifNotNil: [ :number | ^ number asFloat ] ].
	^ self mismatch: value named: aName
]

{ #category : 'objects' }
CELType >> valueOfField: aName of: anObject in: aRun [
	"Answer the field of one of my values, or a failure. The class of an object that was not declared shows nothing."

	^ CELFailure noFieldsIn: self
]

{ #category : 'converting' }
CELType >> withParameters: types [

	^ self class named: name parameters: types
]

{ #category : 'converting' }
CELType >> withoutOptional [

	^ self isOptional
		  ifTrue: [ self first ]
		  ifFalse: [ self ]
]
