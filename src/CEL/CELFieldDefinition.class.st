"
I say what one field of a message of Protobuf is, as the application knows it. A CELMessageDefinition makes me.

My type name is the name of a scalar of Protobuf such as `int32`, or the full name of a message or of an enumeration.

My label is `singular`, `repeated` or `map`. My presence is `implicit`, `explicit` or `required`: a field with an implicit presence is set when its value is not the default, as in proto3.

For the objects of a class I also say how to read the field, how to ask whether it is set, and how to write it. Each one is a selector or a block. Without a tester, a field that reads as nil is not set.

```smalltalk
order := CELMessageDefinition named: 'shop.Order'.
field := order optional: 'unit_price' type: 'int64'.
field presence. ""#explicit""
field reader. ""#unitPrice""
field tester: #hasUnitPrice.
field ""a CELFieldDefinition(unit_price: int64)""
```
"
Class {
	#name : 'CELFieldDefinition',
	#superclass : 'Object',
	#instVars : [
		'name',
		'typeName',
		'keyTypeName',
		'label',
		'presence',
		'oneof',
		'default',
		'reader',
		'tester',
		'writer',
		'jsonName'
	],
	#category : 'CEL-Protobuf',
	#package : 'CEL',
	#tag : 'Protobuf'
}

{ #category : 'accessing' }
CELFieldDefinition class >> jsonNameOf: aString [
	"The name that Protobuf writes in JSON: `unit_price` is `unitPrice` there."

	^ String new: aString size streamContents: [ :stream |
			  | isStart |
			  isStart := false.
			  aString do: [ :character |
					  character = $_ ifFalse: [
							  stream nextPut: (isStart
									   ifTrue: [ character asUppercase ]
									   ifFalse: [ character ]) ].
					  isStart := character = $_ ] ]
]

{ #category : 'instance creation' }
CELFieldDefinition class >> name: aString type: aTypeName label: aLabel presence: aPresence [

	^ self new
		  setName: aString
		  type: aTypeName
		  label: aLabel
		  presence: aPresence
]

{ #category : 'accessing' }
CELFieldDefinition >> default [
	"The default that the definition of the message gives, or nil if it gives none."

	^ default
]

{ #category : 'testing' }
CELFieldDefinition >> isImplicit [
	"Whether my default is the same as nothing."

	^ presence == #implicit
]

{ #category : 'testing' }
CELFieldDefinition >> isRequired [

	^ presence == #required
]

{ #category : 'accessing' }
CELFieldDefinition >> jsonName [
	"The name of the field in JSON. An extension has no such name, so what I answer for it only serves its accessors."

	^ jsonName
]

{ #category : 'accessing' }
CELFieldDefinition >> jsonName: aString [
	"For a field whose definition has the option `json_name`."

	jsonName := aString
]

{ #category : 'accessing' }
CELFieldDefinition >> keyTypeName [
	"The type of the keys, for a map only."

	^ keyTypeName
]

{ #category : 'accessing' }
CELFieldDefinition >> label [

	^ label
]

{ #category : 'accessing' }
CELFieldDefinition >> name [

	^ name
]

{ #category : 'accessing' }
CELFieldDefinition >> oneof [
	"The name of the group of fields that exclude each other, or nil."

	^ oneof
]

{ #category : 'accessing' }
CELFieldDefinition >> presence [

	^ presence
]

{ #category : 'printing' }
CELFieldDefinition >> printOn: aStream [

	super printOn: aStream.
	aStream << '(' << name << ': '.
	label == #repeated ifTrue: [ aStream << 'repeated ' ].
	keyTypeName ifNotNil: [ aStream << 'map from ' << keyTypeName << ' to ' ].
	aStream << typeName << ')'
]

{ #category : 'accessing' }
CELFieldDefinition >> reader [
	"The selector or the block that reads me from an object. The usual selector is the name of the field, written as in `unitPrice`."

	^ reader
]

{ #category : 'accessing' }
CELFieldDefinition >> reader: aValuable [

	reader := aValuable
]

{ #category : 'initialization' }
CELFieldDefinition >> setDefault: anObject [

	default := anObject
]

{ #category : 'initialization' }
CELFieldDefinition >> setKeyType: aTypeName [

	keyTypeName := aTypeName
]

{ #category : 'initialization' }
CELFieldDefinition >> setName: aString type: aTypeName label: aLabel presence: aPresence [
	"The accessors are symbols that each environment with my schema needs, so I make them once."

	name := aString.
	typeName := aTypeName.
	label := aLabel.
	presence := aPresence.
	jsonName := self class jsonNameOf: self shortName.
	reader := jsonName asSymbol.
	writer := reader asMutator
]

{ #category : 'initialization' }
CELFieldDefinition >> setOneof: aString [

	oneof := aString
]

{ #category : 'accessing' }
CELFieldDefinition >> shortName [
	"The name of an extension has a package before it."

	^ (name splitOn: $.) last
]

{ #category : 'accessing' }
CELFieldDefinition >> tester [

	^ tester
]

{ #category : 'accessing' }
CELFieldDefinition >> tester: aValuable [
	"The selector or the block that says whether I am set in an object. An object that answers a default for a field that is not set needs it."

	tester := aValuable
]

{ #category : 'accessing' }
CELFieldDefinition >> typeName [

	^ typeName
]

{ #category : 'accessing' }
CELFieldDefinition >> writer [
	"The selector with one argument, or the block with the object and the value, that writes me into a new object."

	^ writer
]

{ #category : 'accessing' }
CELFieldDefinition >> writer: aSelectorOrBlock [

	writer := aSelectorOrBlock
]

{ #category : 'accessing' }
CELFieldDefinition >> writerBlock [
	"My writer as a block. In Pharo 13 a selector does not understand `value:value:`."

	^ writer isSymbol
		  ifTrue: [ [ :object :value | object perform: writer with: value ] ]
		  ifFalse: [ writer ]
]
