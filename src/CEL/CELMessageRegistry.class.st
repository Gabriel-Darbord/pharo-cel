"
I hold the messages and the enumerations that one CELEnvironment knows, and make them from the schemas that it gets.

What I make belongs to my environment alone. Two environments with the same CELProtobufSchema have two types of the same name, and neither accepts the messages of the other.

```smalltalk
schema := CELProtobufSchema new.
schema message: 'shop.Order' do: [ :order | order field: 'id' type: 'string' ].
one := CELEnvironment new schema: schema.
two := CELEnvironment new schema: schema.
(one messageNamed: 'shop.Order') = (one messageNamed: 'shop.Order'). ""true""
(one messageNamed: 'shop.Order') = (two messageNamed: 'shop.Order'). ""false""
CELEnvironment new messageNamed: 'shop.Order' ""nil""
```

A schema is added as a whole: if one part of it is wrong, I stay as I was.
"
Class {
	#name : 'CELMessageRegistry',
	#superclass : 'Object',
	#instVars : [
		'environment',
		'schemas',
		'types',
		'unpackers',
		'kinds',
		'lastFound'
	],
	#category : 'CEL-Protobuf',
	#package : 'CEL',
	#tag : 'Protobuf'
}

{ #category : 'instance creation' }
CELMessageRegistry class >> for: anEnvironment [

	^ self new setEnvironment: anEnvironment
]

{ #category : 'accessing' }
CELMessageRegistry class >> standardMessages [
	"The messages of Protobuf itself that are no other form of a value of CEL. A schema that needs them can leave them out."

	^ {
		  (CELMessageDefinition named: 'google.protobuf.Empty').
		  ((CELMessageDefinition named: 'google.protobuf.FieldMask')
			   repeated: 'paths' type: 'string';
			   yourself) }
]

{ #category : 'adding' }
CELMessageRegistry >> add: aSchema [
	"All new types are made before the fields, because a field can have the type of any of them. My environment changes only when everything is right."

	| known messages newTypes newFields |
	(schemas includes: aSchema) ifTrue: [ ^ self ].
	known := kinds copy.
	(self enumsOf: aSchema) do: [ :each | self add: (CELEnumKind on: each) named: each name to: known ].
	messages := self messagesOf: aSchema.
	newTypes := messages collect: [ :each |
			            | type |
			            type := CELProtobufType for: each.
			            self add: (CELMessageKind new setType: type) named: each name to: known.
			            type ].
	messages with: newTypes do: [ :each :type | type setFields: (self fieldsOf: each in: known) ].
	newFields := self extensionsOf: aSchema in: known.
	self checkClassesOf: messages.
	kinds := known.
	schemas add: aSchema.
	newFields do: [ :each | each key addField: each value ].
	newTypes do: [ :type | self install: type ].
	types do: [ :type | type forgetReachableTypes ].
	(self enumsOf: aSchema) do: [ :each | self installConstantsOf: each ].
	unpackers add: aSchema unpacker
]

{ #category : 'adding' }
CELMessageRegistry >> add: aKind named: aName to: known [

	(known includesKey: aName) ifTrue: [ self signalDeclared: aName ].
	(environment knowsType: aName) ifTrue: [ self signalDeclared: aName ].
	known at: aName put: aKind
]

{ #category : 'private' }
CELMessageRegistry >> checkClassesOf: messages [

	| classes |
	classes := messages collect: [ :each | each describedClass ] thenReject: [ :each | each isNil ].
	classes do: [ :each | environment checkClass: each ].
	classes asIdentitySet size = classes size ifFalse: [ CELSignatureError signal: 'Two messages have the same class' ]
]

{ #category : 'private' }
CELMessageRegistry >> enumsOf: aSchema [
	"The enumeration of the null is known to every environment."

	^ aSchema enums reject: [ :each | each name = 'google.protobuf.NullValue' ]
]

{ #category : 'private' }
CELMessageRegistry >> extensionsOf: aSchema in: known [
	"Answer associations from a type to a field. A schema can extend the messages of another one that came before it."

	| added |
	added := Set new.
	^ aSchema extensions collect: [ :each |
			  | type name |
			  type := self messageTypeNamed: each key in: known.
			  name := each value name.
			  ((type fieldNamed: name) isNotNil or: [ added includes: each key -> name ]) ifTrue: [ self signalDeclared: name ].
			  added add: each key -> name.
			  type -> ((self fieldFor: each value in: known)
				   beExtension;
				   yourself) ]
]

{ #category : 'private' }
CELMessageRegistry >> fieldFor: aDefinition in: known [

	| field |
	field := CELMessageField new setDefinition: aDefinition kind: (self kindFor: aDefinition in: known).
	aDefinition default ifNotNil: [ :default | field setDefault: default in: (environment runWith: Dictionary new) ].
	^ field
]

{ #category : 'private' }
CELMessageRegistry >> fieldsOf: aMessage in: known [

	| fields |
	fields := aMessage fields collect: [ :each | self fieldFor: each in: known ].
	aMessage fields with: fields do: [ :definition :field |
			definition oneof ifNotNil: [ :oneof |
					field setSiblings: ((1 to: fields size)
							 select: [ :index | (aMessage fields at: index) oneof = oneof and: [ (fields at: index) ~~ field ] ]
							 thenCollect: [ :index | fields at: index ]) ] ].
	^ fields
]

{ #category : 'adding' }
CELMessageRegistry >> install: aType [

	types at: aType runtimeName put: aType.
	environment addMessageType: aType
]

{ #category : 'adding' }
CELMessageRegistry >> installConstantsOf: anEnum [

	anEnum namesAndNumbersDo: [ :name :number | environment constant: anEnum name , '.' , name type: CELType int value: number ]
]

{ #category : 'private' }
CELMessageRegistry >> isWellKnown: aDefinition [
	"A rule sees such a message as another value, whatever its definition is."

	^ CELMessageType wellKnown includesKey: aDefinition name
]

{ #category : 'private' }
CELMessageRegistry >> keyKindOf: aDefinition in: known [

	| kind |
	kind := self kindNamed: aDefinition keyTypeName of: aDefinition in: known.
	kind canBeKey ifFalse: [
			CELSignatureError signal: ('The keys of the map "{1}" cannot be of the type "{2}"' format: {
						 aDefinition name.
						 aDefinition keyTypeName }) ].
	^ kind
]

{ #category : 'private' }
CELMessageRegistry >> kindFor: aDefinition in: known [

	| kind |
	kind := self kindNamed: aDefinition typeName of: aDefinition in: known.
	aDefinition label == #repeated ifTrue: [ ^ CELRepeatedKind of: kind ].
	aDefinition label == #map ifTrue: [ ^ CELMapKind from: (self keyKindOf: aDefinition in: known) to: kind ].
	^ kind
]

{ #category : 'accessing' }
CELMessageRegistry >> kindNamed: aName [
	"Answer the CELFieldKind for the name of a scalar, a message or an enumeration, or nil."

	^ kinds at: aName ifAbsent: [ nil ]
]

{ #category : 'private' }
CELMessageRegistry >> kindNamed: aName of: aDefinition in: known [

	^ known at: aName ifAbsent: [
			  CELSignatureError signal: ('The type "{1}" of the field "{2}" is not declared' format: {
						   aName.
						   aDefinition name }) ]
]

{ #category : 'private' }
CELMessageRegistry >> messageTypeNamed: aName in: known [

	| kind |
	kind := known at: aName ifAbsent: [ nil ].
	(kind isNil or: [ kind messageTypes isEmpty ]) ifTrue: [
		CELSignatureError signal: ('There is no message "{1}" to extend' format: { aName }) ].
	^ kind type
]

{ #category : 'private' }
CELMessageRegistry >> messagesOf: aSchema [

	| messages |
	messages := aSchema messages reject: [ :each | self isWellKnown: each ].
	^ messages , (self class standardMessages reject: [ :standard |
		   (types includesKey: standard name) or: [ messages anySatisfy: [ :each | each name = standard name ] ] ])
]

{ #category : 'private' }
CELMessageRegistry >> objectIn: anAny [
	"Answer an object of the program, nil, or a CELFailure."

	^ [
		  unpackers do: [ :each | (each value: anAny) ifNotNil: [ :object | ^ object ] ].
		  nil ]
		  on: CELInterruption errorsOfTheProgram
		  do: [ :error |
				  CELFailure
					  kind: #functionError
					  message: ('The "{1}" in "google.protobuf.Any" could not be read' format: { anAny typeName })
					  cause: error ]
]

{ #category : 'initialization' }
CELMessageRegistry >> setEnvironment: anEnvironment [

	environment := anEnvironment.
	schemas := IdentitySet new.
	kinds := CELFieldKind standard.
	types := Dictionary new.
	lastFound := nil -> nil.
	unpackers := OrderedCollection new
]

{ #category : 'errors' }
CELMessageRegistry >> signalDeclared: aName [

	CELSignatureError signal: ('{1} is declared already' format: { aName })
]

{ #category : 'accessing' }
CELMessageRegistry >> typeNamed: aName [
	"Answer a CELProtobufType or nil. A rule often reads many messages of one type, so I look at the last one first. Processes can share me, so its name and the type are in one object. A type never goes away."

	| last |
	last := lastFound.
	last key = aName ifTrue: [ ^ last value ].
	^ types
		  at: aName
		  ifPresent: [ :type |
				  lastFound := type name asString -> type.
				  type ]
		  ifAbsent: [ nil ]
]

{ #category : 'evaluating' }
CELMessageRegistry >> unpack: anAny in: aRun [
	"Ask the blocks of the schemas in turn."

	| object |
	(self kindNamed: anAny typeName) ifNil: [ ^ CELFailure unknownType: anAny typeName ].
	object := self objectIn: anAny.
	object ifNil: [
		^ CELFailure kind: #unknownType message: ('Nothing can read the "{1}" in "google.protobuf.Any"' format: { anAny typeName }) ].
	^ object isCELValue
		  ifTrue: [ self valueOf: object in: anAny in: aRun ]
		  ifFalse: [ object ]
]

{ #category : 'evaluating' }
CELMessageRegistry >> valueOf: anObject in: anAny in: aRun [
	"The object of the application must be a message of the type that the CELAny names, and my environment must know the type."

	| kind object |
	kind := self kindNamed: anAny typeName.
	kind ifNil: [ ^ CELFailure unknownType: anAny typeName ].
	object := kind valueFromProgram: anObject named: 'The message in "google.protobuf.Any"' in: aRun.
	^ object isCELValue
		  ifTrue: [ kind read: object in: aRun ]
		  ifFalse: [ object ]
]
