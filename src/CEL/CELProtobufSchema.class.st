"
I am the adapter between an application that uses Protobuf and the rules: I say which messages and enumerations there are, and how to read them. The application fills me from what its library for Protobuf knows. I read no `.proto` file and no bytes.

```smalltalk
schema := CELProtobufSchema new.
schema enum: 'shop.Status' values: { 'UNKNOWN' -> 0. 'OPEN' -> 1 }.
schema message: 'shop.Order' do: [ :order |
	order
		optional: 'limit' type: 'int32';
		field: 'status' type: 'shop.Status' ].
rule := CELEnvironment new
	        schema: schema;
	        container: 'shop';
	        variable: 'order' type: 'shop.Order';
	        compile: 'has(order.limit) && order.status == Status.OPEN'.
rule valueWith: { 'order' -> (CELRecord type: 'shop.Order' fields: { 'limit' -> 0. 'status' -> 1 }) }. ""true""
rule valueWith: { 'order' -> (CELRecord type: 'shop.Order' fields: { 'status' -> 1 }) } ""false""
```

An environment makes types of its own from me. So the types stay in the environment, and several environments can use me. Two environments can know two editions of one message: give each one its own schema.

`extension:type:of:` adds a field to a message, also to one of a schema that the environment got before, and `extension:type:of:default:` one with a default. `unpack:` gives the block that reads the bytes of a `google.protobuf.Any`: see CELAny.
"
Class {
	#name : 'CELProtobufSchema',
	#superclass : 'Object',
	#instVars : [
		'enums',
		'messages',
		'extensions',
		'unpacker'
	],
	#category : 'CEL-Protobuf',
	#package : 'CEL',
	#tag : 'Protobuf'
}

{ #category : 'private' }
CELProtobufSchema >> addExtension: aName type: aTypeName label: aLabel presence: aPresence to: aMessageName [

	| field |
	field := CELFieldDefinition
		         name: aName
		         type: aTypeName
		         label: aLabel
		         presence: aPresence.
	extensions add: aMessageName -> field.
	^ field
]

{ #category : 'declaring' }
CELProtobufSchema >> enum: aName values: associations [
	"The name is the full one. The associations go from a name to a number, in the order of the definition."

	| enum |
	enum := CELEnumDefinition named: aName values: associations.
	enums add: enum.
	^ enum
]

{ #category : 'accessing' }
CELProtobufSchema >> enums [

	^ enums
]

{ #category : 'declaring' }
CELProtobufSchema >> extension: aName type: aTypeName of: aMessageName [
	"Add a field with a full name to a message of proto2. A rule reads it as `message.`package.name``, or with `proto.getExt`."

	^ self
		  addExtension: aName
		  type: aTypeName
		  label: #singular
		  presence: #explicit
		  to: aMessageName
]

{ #category : 'declaring' }
CELProtobufSchema >> extension: aName type: aTypeName of: aMessageName default: aValue [
	"The value is what a rule reads when the message does not have the extension."

	^ (self extension: aName type: aTypeName of: aMessageName)
		  setDefault: aValue;
		  yourself
]

{ #category : 'accessing' }
CELProtobufSchema >> extensions [
	"Associations from the name of a message to a field."

	^ extensions
]

{ #category : 'initialization' }
CELProtobufSchema >> initialize [

	super initialize.
	enums := OrderedCollection new.
	messages := OrderedCollection new.
	extensions := OrderedCollection new.
	unpacker := [ :any | nil ]
]

{ #category : 'declaring' }
CELProtobufSchema >> message: aName do: aBlock [
	"The name is the full one: `shop.Order.Line` for a message that is defined in another one. The block gets a CELMessageDefinition."

	| message |
	message := CELMessageDefinition named: aName.
	aBlock value: message.
	messages add: message.
	^ message
]

{ #category : 'accessing' }
CELProtobufSchema >> messages [

	^ messages
]

{ #category : 'declaring' }
CELProtobufSchema >> repeatedExtension: aName type: aTypeName of: aMessageName [

	^ self
		  addExtension: aName
		  type: aTypeName
		  label: #repeated
		  presence: #implicit
		  to: aMessageName
]

{ #category : 'declaring' }
CELProtobufSchema >> unpack: aBlock [
	"The block gets a CELAny and answers the message in it, or nil if it does not know the type."

	unpacker := aBlock
]

{ #category : 'accessing' }
CELProtobufSchema >> unpacker [

	^ unpacker
]
