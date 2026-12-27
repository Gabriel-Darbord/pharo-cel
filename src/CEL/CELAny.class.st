"
I am a `google.protobuf.Any`: a message, and the address of its type. A rule never sees me, only the message in me.

The application makes me from the address and the bytes. The library cannot read the bytes, so it asks the block that the application gave to its CELProtobufSchema. The block answers a CELRecord, an object of a class that is declared, or a value such as an Integer for a `google.protobuf.Int64Value`. It answers nil if it does not know the type.

```smalltalk
schema := CELProtobufSchema new.
schema message: 'shop.Note' do: [ :note | note field: 'text' type: 'string' ].
schema unpack: [ :any | any typeName = 'shop.Note' ifTrue: [ CELRecord type: 'shop.Note' fields: { 'text' -> any bytes utf8Decoded } ] ].
rule := CELEnvironment new
	        schema: schema;
	        variable: 'note' type: 'google.protobuf.Any';
	        compile: 'note.text'.
rule valueWith: { 'note' -> (CELAny typeUrl: 'type.googleapis.com/shop.Note' bytes: 'hello' utf8Encoded) }. ""'hello'""
held := CELAny holding: (CELRecord type: 'shop.Note' fields: { 'text' -> 'hi' }) named: 'shop.Note'.
rule valueWith: { 'note' -> held } ""'hi'""
```

If a rule or the application already has the message, I hold it without bytes. The application gives it in the same forms as the block does.
"
Class {
	#name : 'CELAny',
	#superclass : 'Object',
	#instVars : [
		'typeUrl',
		'bytes',
		'value'
	],
	#category : 'CEL-Protobuf',
	#package : 'CEL',
	#tag : 'Protobuf'
}

{ #category : 'instance creation' }
CELAny class >> holding: aValue named: aTypeName [
	"The message itself, so nobody has to read bytes. The application can give what it gives for a message anywhere else, such as a CELRecord."

	^ self new setTypeUrl: 'type.googleapis.com/' , aTypeName value: aValue
]

{ #category : 'accessing' }
CELAny class >> messageNames [
	"The message of Protobuf that holds a value, by the name of its type in a rule."

	^ Dictionary newFromPairs:
		  #( 'null_type' 'google.protobuf.Value' 'bool' 'google.protobuf.BoolValue' 'int' 'google.protobuf.Int64Value'
		     'uint' 'google.protobuf.UInt64Value' 'double' 'google.protobuf.DoubleValue' 'string' 'google.protobuf.StringValue'
		     'bytes' 'google.protobuf.BytesValue' 'google.protobuf.Timestamp' 'google.protobuf.Timestamp' 'google.protobuf.Duration'
		     'google.protobuf.Duration' 'list' 'google.protobuf.ListValue' 'map' 'google.protobuf.Struct' )
]

{ #category : 'instance creation' }
CELAny class >> packing: aValue in: aRun [
	"Answer one of me with the value of CEL, or a CELFailure. A list and a map are kept as JSON."

	| type typeName content |
	type := aValue celType.
	typeName := self messageNames at: type runtimeName ifAbsent: [
			        ^ CELFailure
				          kind: #typeMismatch
				          message: ('A value of the type "{1}" cannot be in "google.protobuf.Any"' format: { type runtimeName }) ].
	content := (type isList or: [ type isMap ])
		         ifTrue: [ aValue celJSONIn: aRun ]
		         ifFalse: [ aValue ].
	^ content isCELValue
		  ifTrue: [ self holding: content named: typeName ]
		  ifFalse: [ content ]
]

{ #category : 'instance creation' }
CELAny class >> typeUrl: aString bytes: aByteArray [
	"The address ends with the full name of the type, after a slash."

	^ self new setTypeUrl: aString bytes: aByteArray
]

{ #category : 'values' }
CELAny >> asCELAnyIn: aRun [
	"What the application put into me can be an object of its own, so it becomes a value of CEL. Bytes are read only if a rule needs the message."

	| held |
	bytes ifNotNil: [ ^ self ].
	held := self asCELValueIn: aRun.
	^ held isCELValue
		  ifTrue: [ self class holding: held named: self typeName ]
		  ifFalse: [ held ]
]

{ #category : 'values' }
CELAny >> asCELValueIn: aRun [
	"I come from the application. What a rule packs is a value of CEL already, and `unpackedIn:` answers it."

	^ bytes ifNil: [ aRun environment valueOf: value in: self in: aRun ] ifNotNil: [ self unpackedIn: aRun ]
]

{ #category : 'converting' }
CELAny >> asPharoValueIn: aRun [
	"The bytes stay as they are. What a rule put into me needs no box, but an unsigned number keeps its own, because the type would be lost."

	bytes ifNotNil: [ ^ self ].
	^ value celType == CELType uint
		  ifTrue: [ value ]
		  ifFalse: [ value asPharoValueIn: aRun ]
]

{ #category : 'accessing' }
CELAny >> bytes [
	"The message as Protobuf writes it, or nil if I hold the message itself."

	^ bytes
]

{ #category : 'converting' }
CELAny >> celJSONIn: aRun [
	"The address of the type is beside the fields of the message, or beside the value if it has another form in JSON."

	| message json keys values |
	self isEmpty ifTrue: [ ^ CELEntriesMap keys: #(  ) values: #(  ) ifRepeated: [  ] ].
	message := self unpackedIn: aRun.
	message isCELValue ifFalse: [ ^ message ].
	json := (aRun environment messageKindNamed: self typeName) jsonFor: message in: aRun.
	json isCELValue ifFalse: [ ^ json ].
	message celType isMessageWithFields
		ifTrue: [
				keys := json keysIn: aRun.
				values := json values ]
		ifFalse: [
				keys := #( 'value' ).
				values := { json } ].
	aRun spend: keys size.
	^ CELEntriesMap keys: { '@type' } , keys values: { typeUrl } , values ifRepeated: [ self error: 'A field is named @type' ]
]

{ #category : 'comparing' }
CELAny >> is: anAny in: aRun [
	"Two messages of different types are never equal, also if a rule sees two equal numbers in them. If one of them cannot be read, the bytes decide."

	| mine other |
	typeUrl = anAny typeUrl ifFalse: [ ^ false ].
	(bytes isNotNil and: [ anAny bytes isNotNil and: [ bytes celEquals: anAny bytes in: aRun ] ]) ifTrue: [ ^ true ].
	mine := self unpackedIn: aRun.
	mine isCELValue ifFalse: [ ^ false ].
	other := anAny unpackedIn: aRun.
	^ other isCELValue and: [ mine celEquals: other in: aRun ]
]

{ #category : 'testing' }
CELAny >> isEmpty [
	"Whether nobody put a message into me. That is allowed, but a rule cannot read me."

	^ typeUrl isEmpty and: [ bytes isNotNil and: [ bytes isEmpty ] ]
]

{ #category : 'printing' }
CELAny >> printOn: aStream [

	super printOn: aStream.
	aStream << '(' << typeUrl.
	bytes ifNil: [
			aStream << ': '.
			aStream print: value ].
	aStream << ')'
]

{ #category : 'initialization' }
CELAny >> setTypeUrl: aString bytes: aByteArray [

	typeUrl := aString.
	bytes := aByteArray
]

{ #category : 'initialization' }
CELAny >> setTypeUrl: aString value: aValue [

	typeUrl := aString.
	value := aValue
]

{ #category : 'accessing' }
CELAny >> typeName [
	"The full name of the type, such as `shop.Order`."

	^ typeUrl copyAfterLast: $/
]

{ #category : 'accessing' }
CELAny >> typeUrl [

	^ typeUrl
]

{ #category : 'converting' }
CELAny >> unpackedIn: aRun [
	"Answer the value of CEL that is in me, or a CELFailure."

	bytes ifNil: [ ^ value ].
	aRun spend: 10 + bytes celReadingCost.
	^ aRun environment unpack: self in: aRun
]
