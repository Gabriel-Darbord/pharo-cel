"
I say what fields a message of Protobuf has. A CELProtobufSchema holds me.

- `field:type:` is a field as proto3 writes it: a number or a text that is the default is not set.
- `optional:type:` is one that knows whether it was set. All fields of proto2 are so. `optional:type:default:` gives it a default of its own.
- `required:type:` is one that a message of proto2 must have.
- `repeated:type:` is a list, and `map:from:to:` is a map.
- The fields that `oneof:do:` declares in its block exclude each other.

With `class:` the messages are objects of a class of the application. Without it they are CELRecords.

```smalltalk
order := CELMessageDefinition named: 'shop.Order'.
order
	field: 'id' type: 'string';
	optional: 'limit' type: 'int32';
	repeated: 'lines' type: 'shop.Line';
	oneof: 'payment' do: [ order field: 'card' type: 'string'; field: 'cash' type: 'int64' ].
order fields collect: [ :field | field name ] ""#('id' 'limit' 'lines' 'card' 'cash')""
```
"
Class {
	#name : 'CELMessageDefinition',
	#superclass : 'Object',
	#instVars : [
		'name',
		'fields',
		'describedClass',
		'unknownFields',
		'currentOneof'
	],
	#category : 'CEL-Protobuf',
	#package : 'CEL',
	#tag : 'Protobuf'
}

{ #category : 'instance creation' }
CELMessageDefinition class >> named: aString [
	"The name is the full one, with the package and without a dot before it."

	^ self new setName: aString
]

{ #category : 'private' }
CELMessageDefinition >> add: aFieldDefinition [

	(fields anySatisfy: [ :each | each name = aFieldDefinition name ]) ifTrue: [
			CELSignatureError signal: ('The message "{1}" has two fields "{2}"' format: {
						 name.
						 aFieldDefinition name }) ].
	fields add: aFieldDefinition.
	^ aFieldDefinition
]

{ #category : 'private' }
CELMessageDefinition >> add: aName type: aTypeName label: aLabel presence: aPresence [
	"A field of a group always knows whether it was set. A list, a map and a required field cannot be in one."

	| field |
	(currentOneof isNotNil and: [ aLabel ~~ #singular or: [ aPresence == #required ] ]) ifTrue: [
			CELSignatureError signal: ('The field "{1}" cannot be in the oneof "{2}"' format: {
						 aName.
						 currentOneof }) ].
	field := CELFieldDefinition
		         name: aName
		         type: aTypeName
		         label: aLabel
		         presence: (currentOneof ifNil: [ aPresence ] ifNotNil: [ #explicit ]).
	field setOneof: currentOneof.
	^ self add: field
]

{ #category : 'declaring' }
CELMessageDefinition >> class: aClass [
	"My messages are objects of this class. A rule that writes one gets it with `new` and the writers of the fields."

	describedClass := aClass
]

{ #category : 'accessing' }
CELMessageDefinition >> describedClass [

	^ describedClass
]

{ #category : 'declaring' }
CELMessageDefinition >> field: aName type: aTypeName [
	"A field of proto3 without a label. A number or a text is set when it is not the default. A field that holds a message knows whether it was set."

	^ self
		  add: aName
		  type: aTypeName
		  label: #singular
		  presence: #implicit
]

{ #category : 'accessing' }
CELMessageDefinition >> fields [

	^ fields asArray
]

{ #category : 'initialization' }
CELMessageDefinition >> initialize [

	super initialize.
	fields := OrderedCollection new
]

{ #category : 'declaring' }
CELMessageDefinition >> map: aName from: aKeyTypeName to: aTypeName [

	^ (self
		   add: aName
		   type: aTypeName
		   label: #map
		   presence: #implicit)
		  setKeyType: aKeyTypeName;
		  yourself
]

{ #category : 'accessing' }
CELMessageDefinition >> name [

	^ name
]

{ #category : 'declaring' }
CELMessageDefinition >> oneof: aName do: aBlock [
	"At most one of the fields that the block declares can be set."

	currentOneof := aName.
	aBlock ensure: [ currentOneof := nil ]
]

{ #category : 'declaring' }
CELMessageDefinition >> optional: aName type: aTypeName [
	"A field that knows whether it was set, also to its default."

	^ self
		  add: aName
		  type: aTypeName
		  label: #singular
		  presence: #explicit
]

{ #category : 'declaring' }
CELMessageDefinition >> optional: aName type: aTypeName default: anObject [
	"The default is what a rule reads when the field is not set."

	^ (self optional: aName type: aTypeName)
		  setDefault: anObject;
		  yourself
]

{ #category : 'printing' }
CELMessageDefinition >> printOn: aStream [

	super printOn: aStream.
	aStream << '(' << name << ')'
]

{ #category : 'declaring' }
CELMessageDefinition >> repeated: aName type: aTypeName [

	^ self
		  add: aName
		  type: aTypeName
		  label: #repeated
		  presence: #implicit
]

{ #category : 'declaring' }
CELMessageDefinition >> required: aName type: aTypeName [
	"A message without this field can be read, but it has no form in JSON and cannot be put into a `google.protobuf.Any`."

	^ self
		  add: aName
		  type: aTypeName
		  label: #singular
		  presence: #required
]

{ #category : 'initialization' }
CELMessageDefinition >> setName: aString [

	name := aString
]

{ #category : 'accessing' }
CELMessageDefinition >> unknownFields [

	^ unknownFields
]

{ #category : 'declaring' }
CELMessageDefinition >> unknownFields: aValuable [
	"The selector or the block that answers what the library for Protobuf kept of the fields that it does not know. It is only compared, with `=`."

	unknownFields := aValuable
]
