"
I am the messages of one file of the directory `conformance/schemas`, and I need no class for them. The command `schema-json` in `tools/` writes such a file from the `.proto` files.
I make a CELProtobufSchema from the file, and CELRecords from the form that Protobuf gives to a message in JSON.
```smalltalk
fixture := CELSchemaFixture named: 'test_all_types'.
fixture schema messages size.
fixture recordOf: 'cel.expr.conformance.proto3.TestAllTypes' from: { 'singleInt64' -> '7' } asDictionary ""cel.expr.conformance.proto3.TestAllTypes{single_int64: 7}""
```
The file also has some messages in bytes, with what is in them. So I can read the bytes of these messages and of no others.
"
Class {
	#name : 'CELSchemaFixture',
	#superclass : 'Object',
	#instVars : [
		'json',
		'schema',
		'fieldsByMessage'
	],
	#classInstVars : [
		'fixtures'
	],
	#category : 'CEL-Tests-Conformance',
	#package : 'CEL-Tests',
	#tag : 'Conformance'
}

{ #category : 'instance creation' }
CELSchemaFixture class >> all [
	"The messages of the official suite and those of the shop, together."

	^ self fixtures at: #all ifAbsentPut: [
			  | files |
			  files := #( 'test_all_types' 'shop' ) collect: [ :each | self jsonIn: each ].
			  self new setJSON:
				  (files first keys collect: [ :key | key -> (files flatCollect: [ :file | file at: key ifAbsent: [ #(  ) ] ]) ]) asDictionary ]
]

{ #category : 'private' }
CELSchemaFixture class >> fixtures [

	^ fixtures ifNil: [ fixtures := Dictionary new ]
]

{ #category : 'private' }
CELSchemaFixture class >> jsonIn: aFileName [

	^ (CELRepository fileNamed: 'conformance/schemas/' , aFileName , '.json') readStreamDo: [ :stream | STONJSON fromStream: stream ]
]

{ #category : 'instance creation' }
CELSchemaFixture class >> named: aFileName [
	"Each file is read once. See #reset."

	^ self fixtures at: aFileName ifAbsentPut: [ self new setJSON: (self jsonIn: aFileName) ]
]

{ #category : 'class initialization' }
CELSchemaFixture class >> reset [
	"Read the files again when they are needed."

	<script>
	fixtures := nil
]

{ #category : 'instance creation' }
CELSchemaFixture class >> testAllTypes [
	"The messages of the official suite."

	^ self named: 'test_all_types'
]

{ #category : 'reading' }
CELSchemaFixture >> anyFrom: aDictionary [
	"With an address, the message is beside it in JSON. Without one, there are only bytes, or nothing. A record says itself what its type is."

	| url name |
	url := aDictionary
		       at: '@type'
		       ifAbsent: [ ^ CELAny typeUrl: '' bytes: (aDictionary at: 'value' ifAbsent: [ '' ]) base64Decoded asByteArray ].
	name := url copyAfterLast: $/.
	(fieldsByMessage includesKey: name) ifTrue: [ ^ self recordOf: name from: aDictionary ].
	name = 'google.protobuf.Empty' ifTrue: [ ^ self valueOf: name from: aDictionary ].
	^ (#( 'google.protobuf.FieldMask' 'google.protobuf.Any' ) includes: name)
		  ifTrue: [ self valueOf: name from: (aDictionary at: 'value') ]
		  ifFalse: [ CELAny holding: (self valueOf: name from: (aDictionary at: 'value')) named: name ]
]

{ #category : 'private' }
CELSchemaFixture >> declare: aField in: aMessage [

	| declared |
	aField
		at: 'oneof'
		ifPresent: [ :oneof | aMessage oneof: oneof do: [ declared := self declareSingle: aField in: aMessage ] ]
		ifAbsent: [ declared := self declareSingle: aField in: aMessage ].
	declared jsonName: (aField at: 'jsonName')
]

{ #category : 'private' }
CELSchemaFixture >> declareExtension: aField in: aSchema [

	| declared |
	declared := (aField at: 'label') = 'repeated'
		            ifTrue: [ aSchema repeatedExtension: (aField at: 'name') type: (aField at: 'type') of: (aField at: 'extends') ]
		            ifFalse: [ aSchema extension: (aField at: 'name') type: (aField at: 'type') of: (aField at: 'extends') ].
	aField at: 'default' ifPresent: [ :default | declared setDefault: (self valueOf: (aField at: 'type') from: default) ]
]

{ #category : 'private' }
CELSchemaFixture >> declareSingle: aField in: aMessage [

	| name type |
	name := aField at: 'name'.
	type := aField at: 'type'.
	(aField at: 'label') = 'repeated' ifTrue: [ ^ aMessage repeated: name type: type ].
	(aField at: 'label') = 'map' ifTrue: [ ^ aMessage map: name from: (aField at: 'key') to: type ].
	(aField at: 'presence') = 'required' ifTrue: [ ^ aMessage required: name type: type ].
	(aField at: 'presence') = 'implicit' ifTrue: [ ^ aMessage field: name type: type ].
	^ aField
		  at: 'default'
		  ifPresent: [ :default | aMessage optional: name type: type default: (self valueOf: type from: default) ]
		  ifAbsent: [ aMessage optional: name type: type ]
]

{ #category : 'private' }
CELSchemaFixture >> index: aField in: fields [
	"JSON can use both names of a field."

	fields
		at: (aField at: 'name') put: aField;
		at: (aField at: 'jsonName') put: aField
]

{ #category : 'private' }
CELSchemaFixture >> keyOf: aTypeName from: aString [
	"In JSON each key is a text."

	^ aTypeName = 'bool'
		  ifTrue: [ aString = 'true' ]
		  ifFalse: [ self valueOf: aTypeName from: aString ]
]

{ #category : 'reading' }
CELSchemaFixture >> messageIn: anAny [
	"Answer the message for the bytes, or nil if the file does not have them."

	(json at: 'packed') do: [ :each |
			((each at: 'typeUrl') = anAny typeUrl and: [ (each at: 'bytes') base64Decoded asByteArray = anAny bytes ]) ifTrue: [
					^ (self recordOf: anAny typeName from: (each at: 'fields'))
						  unknownFields: (each at: 'unknown' ifAbsent: [ nil ]);
						  yourself ] ].
	^ nil
]

{ #category : 'private' }
CELSchemaFixture >> newSchema [

	| new |
	new := CELProtobufSchema new.
	(json at: 'enums') do: [ :each |
		new enum: (each at: 'name') values: ((each at: 'values') collect: [ :value | (value at: 'name') -> (value at: 'number') ]) ].
	(json at: 'messages') do: [ :each |
		new message: (each at: 'name') do: [ :message | (each at: 'fields') do: [ :field | self declare: field in: message ] ] ].
	(json at: 'extensions') do: [ :each | self declareExtension: each in: new ].
	new unpack: [ :any | self messageIn: any ].
	^ new
]

{ #category : 'private' }
CELSchemaFixture >> numberIn: anEnum for: aNumberOrName [

	aNumberOrName isNumber ifTrue: [ ^ aNumberOrName ].
	^ ((anEnum at: 'values') detect: [ :each | (each at: 'name') = aNumberOrName ]) at: 'number'
]

{ #category : 'reading' }
CELSchemaFixture >> recordOf: aTypeName from: aDictionary [
	"Answer a CELRecord for the fields in JSON. The key `@type` is not one of them."

	| known fields |
	known := fieldsByMessage at: aTypeName.
	fields := Dictionary new.
	aDictionary keysAndValuesDo: [ :key :value |
			key = '@type' ifFalse: [
					| field |
					field := known at: key.
					fields at: (field at: 'name') put: (self valueOfField: field from: value) ] ].
	^ CELRecord type: aTypeName fields: fields
]

{ #category : 'private' }
CELSchemaFixture >> scalar: aTypeName from: aValue [

	(#( 'double' 'float' ) includes: aTypeName) ifTrue: [ ^ CELConformanceValues doubleFrom: aValue ].
	aTypeName = 'bytes' ifTrue: [ ^ aValue base64Decoded asByteArray ].
	(#( 'bool' 'string' ) includes: aTypeName) ifTrue: [ ^ aValue ].
	^ aValue asInteger
]

{ #category : 'accessing' }
CELSchemaFixture >> schema [
	"Several environments can share it."

	^ schema ifNil: [ schema := self newSchema ]
]

{ #category : 'initialization' }
CELSchemaFixture >> setJSON: aDictionary [

	json := aDictionary.
	fieldsByMessage := Dictionary new.
	(json at: 'messages') do: [ :message |
			| fields |
			fields := fieldsByMessage at: (message at: 'name') put: Dictionary new.
			(message at: 'fields') do: [ :each | self index: each in: fields ] ].
	(json at: 'extensions') do: [ :each | self index: each in: (fieldsByMessage at: (each at: 'extends')) ]
]

{ #category : 'reading' }
CELSchemaFixture >> valueOf: aTypeName from: aValue [
	"Answer what a program would have for the value in JSON."

	aTypeName = 'google.protobuf.Any' ifTrue: [ ^ self anyFrom: aValue ].
	(aTypeName beginsWith: 'google.protobuf.') ifTrue: [
		^ self wellKnown: (aTypeName withoutPrefix: 'google.protobuf.') from: aValue ].
	(fieldsByMessage includesKey: aTypeName) ifTrue: [ ^ self recordOf: aTypeName from: aValue ].
	(json at: 'enums') do: [ :each | (each at: 'name') = aTypeName ifTrue: [ ^ self numberIn: each for: aValue ] ].
	^ self scalar: aTypeName from: aValue
]

{ #category : 'reading' }
CELSchemaFixture >> valueOfField: aField from: aValue [

	| type |
	type := aField at: 'type'.
	(aField at: 'label') = 'repeated' ifTrue: [ ^ aValue collect: [ :each | self valueOf: type from: each ] ].
	(aField at: 'label') = 'map' ifTrue: [
			^ (aValue associations collect: [ :each |
				   (self keyOf: (aField at: 'key') from: each key) -> (self valueOf: type from: each value) ]) asDictionary ].
	^ self valueOf: type from: aValue
]

{ #category : 'private' }
CELSchemaFixture >> wellKnown: aName from: aValue [

	(aName = 'Empty' or: [ aName = 'FieldMask' ]) ifTrue: [
			^ CELRecord type: 'google.protobuf.' , aName fields: (aName = 'Empty'
					   ifTrue: [ #(  ) ]
					   ifFalse: [ { ('paths' -> (aValue substrings: ',')) } ]) ].
	aName = 'NullValue' ifTrue: [ ^ 0 ].
	^ CELConformanceValues wellKnown: aName from: aValue
]
