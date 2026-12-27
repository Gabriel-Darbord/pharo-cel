"
I am what a field of a message of Protobuf holds: a number, a text, an enumeration, another message, a list or a map. I know the type that a rule sees, the default, and which values are possible.
```smalltalk
environment := CELEnvironment new schema: CELProtobufSchema new.
kind := environment messageKindNamed: 'int32'.
kind type. ""int""
kind default. ""0""
kind valueFromRule: 7 named: 'The field' in: (environment runWith: Dictionary new). ""7""
(kind valueFromRule: 7000000000 named: 'The field' in: (environment runWith: Dictionary new)) kind ""#overflow""
```
A value has up to three forms. What the program has becomes, with `valueFromProgram:named:in:`, the form that a message keeps. What a rule writes becomes that form too, with `valueFromRule:named:in:`. A rule reads the kept form with `read:in:`. For most of us the kept form is the value of CEL itself; for a `google.protobuf.Any` it is a CELAny.
If a rule writes null where null means nothing, I answer myself, and the field stays as it was.
"
Class {
	#name : 'CELFieldKind',
	#superclass : 'Object',
	#instVars : [
		'type'
	],
	#category : 'CEL-Protobuf',
	#package : 'CEL',
	#tag : 'Protobuf'
}

{ #category : 'accessing' }
CELFieldKind class >> standard [
	"The kinds that need no schema, by the names that a definition of a message uses. They are made for each environment that gets a schema, because they know types."

	| kinds |
	kinds := Dictionary new.
	CELScalarKind all do: [ :kind | kinds at: kind name put: kind ].
	#( 'BoolValue' 'bool' 'BytesValue' 'bytes' 'StringValue' 'string' 'DoubleValue' 'double' 'FloatValue' 'float' 'Int64Value'
	   'int64' 'Int32Value' 'int32' 'UInt64Value' 'uint64' 'UInt32Value' 'uint32' ) pairsDo: [ :wrapper :scalar |
		kinds at: 'google.protobuf.' , wrapper put: (CELWrapperKind of: (kinds at: scalar) named: 'google.protobuf.' , wrapper) ].
	kinds
		at: 'google.protobuf.Timestamp' put: (CELTimeKind type: CELType timestamp default: (CELTimestampFormat fromNanoseconds: 0));
		at: 'google.protobuf.Duration' put: (CELTimeKind type: CELType duration default: (CELDurationFormat fromNanoseconds: 0));
		at: 'google.protobuf.Value' put: (CELJSONKind type: CELType dyn default: nil);
		at: 'google.protobuf.Struct'
		put: (CELJSONKind type: (CELType fromString: 'google.protobuf.Struct') default: CELEntriesMap empty);
		at: 'google.protobuf.ListValue' put: (CELJSONKind type: CELType list default: #(  ));
		at: 'google.protobuf.Any' put: (CELAnyKind new setType: CELType any);
		at: 'google.protobuf.NullValue'
		put: (CELEnumKind on: (CELEnumDefinition named: 'google.protobuf.NullValue' values: { ('NULL_VALUE' -> 0) })).
	^ kinds
]

{ #category : 'estimating' }
CELFieldKind >> assignmentCostOf: aShape [
	"A CELRange for what #valueFromRule:named:in: spends."

	^ CELRange exactly: 0
]

{ #category : 'testing' }
CELFieldKind >> canBeKey [

	^ false
]

{ #category : 'accessing' }
CELFieldKind >> default [
	"What a rule reads when the field is not set: a value of CEL or a CELFailure."

	^ self subclassResponsibility
]

{ #category : 'converting' }
CELFieldKind >> describe: aValue with: aDescriber [
	"Write a value that a message keeps."

	aDescriber describe: aValue
]

{ #category : 'estimating' }
CELFieldKind >> equalityCostOf: aShape [
	"Both messages are read before their values are compared."

	self isDynamic ifTrue: [ ^ CELRange any ].
	^ (self readingCostOf: aShape) * 2 + aShape equalityCost
]

{ #category : 'testing' }
CELFieldKind >> hasPresence [
	"Whether a field of my kind always knows if it was set. In proto3 only those that hold a message do."

	^ true
]

{ #category : 'comparing' }
CELFieldKind >> is: aValue sameAs: anotherValue in: aRun [
	"Both are values that a message keeps."

	^ aValue celEquals: anotherValue in: aRun
]

{ #category : 'testing' }
CELFieldKind >> isDefault: aValue [
	"Whether a field with an implicit presence and this value is not set."

	^ false
]

{ #category : 'testing' }
CELFieldKind >> isDynamic [
	"Whether nothing is known about the size of my values, whatever the type says."

	^ false
]

{ #category : 'testing' }
CELFieldKind >> isSetInProgram: anObject named: aLabel in: aRun [
	"Whether an object that is not nil sets a field with an implicit presence. Answer true, false or a CELFailure."

	| value |
	value := self valueFromProgram: anObject named: aLabel in: aRun.
	^ value isCELValue
		  ifTrue: [ (self isDefault: value) not ]
		  ifFalse: [ value ]
]

{ #category : 'converting' }
CELFieldKind >> jsonFor: aValue in: aRun [
	"Answer the value as Protobuf writes it in JSON, or a CELFailure."

	^ aValue celJSONIn: aRun
]

{ #category : 'accessing' }
CELFieldKind >> messageTypes [
	"The types of the messages that a value of mine can hold directly."

	^ #(  )
]

{ #category : 'private' }
CELFieldKind >> mismatch: aValue named: aLabel [

	^ CELFailure typeOf: aLabel is: aValue celType not: type
]

{ #category : 'comparing' }
CELFieldKind >> partsOf: anObject [
	"Answer how many elements a field of mine has. This is known before one of them is read, so a comparison of two lists of different sizes costs nothing."

	^ 1
]

{ #category : 'converting' }
CELFieldKind >> pharoValueFor: aValue in: aRun [
	"Answer what the program sees of a value that a message keeps."

	^ aValue asPharoValueIn: aRun
]

{ #category : 'printing' }
CELFieldKind >> printOn: aStream [

	super printOn: aStream.
	aStream << '('.
	aStream print: type.
	aStream << ')'
]

{ #category : 'reading' }
CELFieldKind >> read: aValue in: aRun [
	"Answer what a rule sees of a value that a message keeps, or a CELFailure."

	^ aValue
]

{ #category : 'reading' }
CELFieldKind >> readAll: aCollection in: aRun [
	"Answer what a rule reads for each of the kept values, or the first one that is no value."

	aRun spend: aCollection size.
	^ Array new: aCollection size streamContents: [ :stream |
			  aCollection do: [ :each |
					  | value |
					  value := self read: each in: aRun.
					  value isCELValue ifFalse: [ ^ value ].
					  stream nextPut: value ] ]
]

{ #category : 'estimating' }
CELFieldKind >> readingCostOf: aShape [
	"A CELRange for what it costs to read a value of mine from an object of the program."

	^ self isDynamic
		  ifTrue: [ aShape textCost ]
		  ifFalse: [ aShape readingCost ]
]

{ #category : 'converting' }
CELFieldKind >> requireComplete: aValue in: aRun [
	"Stop the rule if a message in the value has not all its required fields."

	
]

{ #category : 'estimating' }
CELFieldKind >> rereadingCostOf: aShape [
	"A CELRange for what it costs to read a value of mine from a message that a rule wrote."

	^ CELRange exactly: 0
]

{ #category : 'testing' }
CELFieldKind >> retainsNull [
	"Whether null is a value of mine, and not only a way to leave a field out."

	^ false
]

{ #category : 'initialization' }
CELFieldKind >> setType: aType [

	type := aType
]

{ #category : 'estimating' }
CELFieldKind >> shapeOfDefault [

	^ type shapeWith: (CELSizeHints sizes: { ('' -> 0) } asDictionary)
]

{ #category : 'estimating' }
CELFieldKind >> shapeOfWritten: aShape [
	"What is known of a value that a rule wrote into a field of mine."

	^ self isDynamic
		  ifTrue: [ CELUnknownShape new ]
		  ifFalse: [ aShape ]
]

{ #category : 'estimating' }
CELFieldKind >> shapeWith: aHints [

	^ type shapeWith: aHints
]

{ #category : 'accessing' }
CELFieldKind >> type [
	"The type that a rule sees."

	^ type
]

{ #category : 'converting' }
CELFieldKind >> valueFromProgram: anObject named: aLabel in: aRun [
	"Answer the value that a message keeps for an object of the program that is not nil, or a CELFailure. If I retain null, nil comes here too."

	^ self subclassResponsibility
]

{ #category : 'converting' }
CELFieldKind >> valueFromRule: aValue named: aLabel in: aRun [
	"Answer the value that a message keeps when a rule writes this one into a field, or a CELFailure. Answer myself if the field is not set by it: null does that."

	^ self subclassResponsibility
]
