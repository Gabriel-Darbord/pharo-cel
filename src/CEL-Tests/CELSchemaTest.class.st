"
I test how an environment gets the messages of Protobuf from a CELProtobufSchema, which mistakes in a schema are found, and that the types stay in their environment.
"
Class {
	#name : 'CELSchemaTest',
	#superclass : 'TestCase',
	#instVars : [
		'schema',
		'environment'
	],
	#category : 'CEL-Tests-Tests',
	#package : 'CEL-Tests',
	#tag : 'Tests'
}

{ #category : 'tests' }
CELSchemaTest >> assertRefused: aString [
	"The environment says what is wrong, and stays as it was."

	self
		should: [ environment schema: schema ]
		raise: CELSignatureError
		whoseDescriptionIncludes: aString
		description: 'The schema was accepted'.
	self assert: (environment messageNamed: 'shop.New') isNil
]

{ #category : 'running' }
CELSchemaTest >> setUp [

	super setUp.
	schema := CELProtobufSchema new.
	environment := CELEnvironment new
]

{ #category : 'tests' }
CELSchemaTest >> testClassOfAnotherType [
	"An object must have one type."

	schema message: 'shop.New' do: [ :order | order class: Point ].
	schema message: 'shop.Other' do: [ :order | order class: Point ].
	self assertRefused: 'Two messages have the same class'.
	environment declare: Point as: 'geometry.Point' with: [ :type | type field: 'x' type: 'int' ].
	schema := CELProtobufSchema new.
	schema message: 'shop.New' do: [ :order | order class: Point ].
	self assertRefused: 'declared already'
]

{ #category : 'tests' }
CELSchemaTest >> testDefaultOfAnExtension [

	| values |
	environment := CELEnvironment extended.
	schema message: 'shop.Order' do: [ :order | order optional: 'id' type: 'string' ].
	schema
		extension: 'gift.count'
		type: 'int32'
		of: 'shop.Order'
		default: 3.
	environment
		schema: schema;
		variable: 'order' type: 'shop.Order'.
	values := { ('order' -> (CELRecord type: 'shop.Order' fields: {  })) }.
	self assert: ((environment compile: 'proto.getExt(order, gift.count)') valueWith: values) equals: 3.
	self deny: ((environment compile: 'proto.hasExt(order, gift.count)') valueWith: values)
]

{ #category : 'tests' }
CELSchemaTest >> testDefinitionOfAWellKnownMessage [
	"An application can give all files that it knows. A `Timestamp` stays a value of CEL."

	schema message: 'google.protobuf.Timestamp' do: [ :timestamp | timestamp field: 'seconds' type: 'int64' ].
	schema enum: 'google.protobuf.NullValue' values: { ('NULL_VALUE' -> 0) }.
	environment schema: schema.
	self assert: (self typeOf: 'google.protobuf.Timestamp{seconds: 1}') equals: 'timestamp'
]

{ #category : 'tests' }
CELSchemaTest >> testExtensionMistakes [

	schema message: 'shop.New' do: [ :order | order optional: 'id' type: 'string' ].
	schema extension: 'gift.note' type: 'string' of: 'shop.Unknown'.
	self assertRefused: 'There is no message "shop.Unknown" to extend'.
	schema := CELProtobufSchema new.
	schema message: 'shop.New' do: [ :order | order optional: 'id' type: 'string' ].
	2 timesRepeat: [ schema extension: 'gift.note' type: 'string' of: 'shop.New' ].
	self assertRefused: 'gift.note is declared already'
]

{ #category : 'tests' }
CELSchemaTest >> testExtensionOfAnotherSchema [

	| extending |
	schema message: 'shop.Order' do: [ :order | order optional: 'id' type: 'string' ].
	extending := CELProtobufSchema new.
	extending
		extension: 'gift.note' type: 'string' of: 'shop.Order';
		repeatedExtension: 'gift.colors' type: 'int32' of: 'shop.Order'.
	environment
		schema: schema;
		variable: 'order' type: 'shop.Order'.
	self should: [ environment compile: 'order.`gift.note`' ] raise: CELTypeError.
	environment schema: extending.
	self assert: (self typeOf: 'order.`gift.note`') equals: 'string'.
	self assert: (self typeOf: 'order.`gift.colors`') equals: 'list<int>'.
	self
		assert: ((environment compile: 'has(order.`gift.note`) ? order.`gift.note` : "none"') valueWith:
				 { ('order' -> (CELRecord type: 'shop.Order' fields: { ('gift.note' -> 'Hello') })) })
		equals: 'Hello'
]

{ #category : 'tests' }
CELSchemaTest >> testImport [
	"A schema can use the messages of the schemas before it. The application says the order."

	| imported |
	imported := CELProtobufSchema new.
	imported message: 'money.Amount' do: [ :amount | amount field: 'cents' type: 'int64' ].
	schema message: 'shop.New' do: [ :order | order field: 'price' type: 'money.Amount' ].
	self assertRefused: 'The type "money.Amount" of the field "price" is not declared'.
	environment
		schema: imported;
		schema: schema.
	self assert: ((environment compile: 'shop.New{price: money.Amount{cents: 5}}.price.cents') valueWith: {  }) equals: 5
]

{ #category : 'tests - several schemas' }
CELSchemaTest >> testMacrosForExtensions [

	| values |
	environment := CELEnvironment extended.
	schema message: 'shop.Order' do: [ :order | order optional: 'id' type: 'string' ].
	schema extension: 'gift.note' type: 'string' of: 'shop.Order'.
	environment
		schema: schema;
		variable: 'order' type: 'shop.Order'.
	values := { ('order' -> (CELRecord type: 'shop.Order' fields: { ('gift.note' -> 'Hello') })) }.
	self assert:
		((environment compile: 'proto.hasExt(order, gift.note) && proto.getExt(order, gift.note) == "Hello"') valueWith: values).
	self deny: ((environment compile: 'proto.hasExt(shop.Order{}, gift.note)') valueWith: values).
	self should: [ environment compile: 'proto.getExt(order, gift.color)' ] raise: CELTypeError.
	#( 'proto.getExt(order, note)' 'proto.hasExt(order, "gift.note")' 'proto.getExt(order, gift().note)' ) do: [ :each |
		self should: [ environment compile: each ] raise: CELSyntaxError ]
]

{ #category : 'tests' }
CELSchemaTest >> testMistakesInAMessage [

	self
		should: [ schema message: 'shop.New' do: [ :order | 2 timesRepeat: [ order field: 'id' type: 'string' ] ] ]
		raise: CELSignatureError.
	self
		should: [ schema message: 'shop.New' do: [ :order | order oneof: 'group' do: [ order repeated: 'id' type: 'string' ] ] ]
		raise: CELSignatureError.
	schema message: 'shop.New' do: [ :order | order map: 'prices' from: 'double' to: 'string' ].
	self assertRefused: 'The keys of the map "prices" cannot be of the type "double"'
]

{ #category : 'tests' }
CELSchemaTest >> testNameDeclaredTwice [

	schema message: 'shop.New' do: [ :order | order field: 'id' type: 'string' ].
	schema enum: 'shop.New' values: { ('OPEN' -> 1) }.
	self assertRefused: 'shop.New is declared already'.
	environment declare: Point as: 'shop.Point' with: [ :type | type field: 'x' type: 'int' ].
	schema := CELProtobufSchema new.
	schema message: 'shop.Point' do: [ :order | order field: 'id' type: 'string' ].
	self assertRefused: 'shop.Point is declared already'
]

{ #category : 'tests' }
CELSchemaTest >> testNamesInAContainer [

	schema enum: 'shop.Status' values: { ('OPEN' -> 1) }.
	schema message: 'shop.Order' do: [ :order | order field: 'first' type: 'shop.Order.Line' ].
	schema enum: 'shop.Order.Kind' values: { ('GIFT' -> 4) }.
	schema message: 'shop.Order.Line' do: [ :line | line field: 'count' type: 'int32' ].
	environment
		schema: schema;
		container: 'shop.parts'.
	#( 'Order{first: Order.Line{count: 2}}' 'shop.Order{first: Order.Line{count: 2}}' '.shop.Order{first: .shop.Order.Line{count: 2}}' )
		do: [ :each | self assert: (self typeOf: each) equals: 'shop.Order' ].
	self assert: ((environment compile: '[Status.OPEN, shop.Status.OPEN, Order.Kind.GIFT]') valueWith: {  }) equals: #( 1 1 4 ).
	self assert: ((environment compile: 'type(Order{}) == Order && Order != Order.Line') valueWith: {  }).
	self should: [ environment compile: 'Line{}' ] raise: CELTypeError.
	self should: [ environment compile: 'Status.CLOSED' ] raise: CELTypeError
]

{ #category : 'tests' }
CELSchemaTest >> testRecursiveMessages [

	schema message: 'shop.Tree' do: [ :tree |
			tree
				field: 'forest' type: 'shop.Forest';
				field: 'name' type: 'string' ].
	schema message: 'shop.Forest' do: [ :forest | forest repeated: 'trees' type: 'shop.Tree' ].
	environment
		schema: schema;
		container: 'shop'.
	self
		assert: ((environment compile: 'Tree{forest: Forest{trees: [Tree{name: "a"}]}}.forest.trees[0].forest.trees') valueWith: {  })
		equals: #(  ).
	self assert: (environment messageNamed: 'Tree') isRecursive
]

{ #category : 'tests' }
CELSchemaTest >> testSameSchemaTwice [
	"Two parts of an application can both add what they import."

	| type |
	schema message: 'shop.Order' do: [ :order | order field: 'id' type: 'string' ].
	type := (environment schema: schema) messageNamed: 'shop.Order'.
	self assert: ((environment schema: schema) messageNamed: 'shop.Order') identicalTo: type
]

{ #category : 'tests' }
CELSchemaTest >> testSchemaThatGrowsLater [
	"An environment read the schema when it got it."

	schema message: 'shop.Order' do: [ :order | order field: 'id' type: 'string' ].
	environment schema: schema.
	schema message: 'shop.Late' do: [ :order | order field: 'id' type: 'string' ].
	self assert: (environment messageNamed: 'shop.Late') isNil
]

{ #category : 'tests' }
CELSchemaTest >> testTypesAsTexts [
	"A declaration needs the full name."

	schema message: 'shop.Order' do: [ :order | order field: 'id' type: 'string' ].
	environment
		schema: schema;
		container: 'shop';
		variable: 'orders' type: 'map<string, list<shop.Order>>'.
	self assert: (self typeOf: 'orders["a"][0].id') equals: 'string'.
	self should: [ environment variable: 'order' type: 'Order' ] raise: CELSignatureError
]

{ #category : 'tests' }
CELSchemaTest >> testTypesOfFields [

	schema enum: 'shop.Status' values: { ('OPEN' -> 1) }.
	schema message: 'shop.Order' do: [ :order |
			order
				field: 'status' type: 'shop.Status';
				field: 'total' type: 'fixed64';
				field: 'weight' type: 'float';
				field: 'limit' type: 'google.protobuf.Int32Value';
				field: 'made' type: 'google.protobuf.Timestamp';
				field: 'data' type: 'google.protobuf.Struct';
				field: 'extra' type: 'google.protobuf.Any';
				repeated: 'states' type: 'shop.Status';
				map: 'parts' from: 'sint32' to: 'shop.Order' ].
	environment
		schema: schema;
		variable: 'order' type: 'shop.Order'.
	#( 'status' 'int' 'total' 'uint' 'weight' 'double' 'limit' 'int_wrapper' 'made' 'timestamp' 'data' 'map<string,dyn>'
	   'extra' 'any' 'states' 'list<int>' 'parts' 'map<int,shop.Order>' ) pairsDo: [ :field :type |
		self assert: field -> (self typeOf: 'order.' , field) equals: field -> type ]
]

{ #category : 'tests' }
CELSchemaTest >> testTypesStayInTheirEnvironment [
	"The same schema gives two types. Neither environment knows the messages of the other one."

	| other message result |
	schema message: 'shop.Order' do: [ :order | order field: 'id' type: 'string' ].
	other := CELEnvironment new schema: schema.
	environment
		schema: schema;
		variable: 'order' type: 'shop.Order';
		variable: 'any' type: 'dyn'.
	self deny: (environment messageNamed: 'shop.Order') equals: (other messageNamed: 'shop.Order').
	self
		should: [
				environment
					variable: 'x' type: (other messageNamed: 'shop.Order');
					compile: 'x == order' ]
		raise: CELTypeError.
	message := (other compile: 'shop.Order{id: "a"}') celValueIn: (other runWith: Dictionary new).
	result := (environment compile: 'order.id') resultWith: { ('order' -> message) }.
	self assert: result kind equals: #typeMismatch.
	self assert: ((environment compile: 'any == shop.Order{id: "a"}') valueWith: { ('any' -> message) }) equals: false.
	self assert: (CELEnvironment new messageNamed: 'shop.Order') isNil.
	self should: [ CELEnvironment new compile: 'shop.Order{}' ] raise: CELTypeError
]

{ #category : 'tests' }
CELSchemaTest >> testWrongDefault [

	schema message: 'shop.New' do: [ :order | order optional: 'limit' type: 'int32' default: 'many' ].
	self assertRefused: 'The default of the field "limit" is wrong'.
	schema := CELProtobufSchema new.
	schema message: 'shop.New' do: [ :order | order optional: 'limit' type: 'int32' default: 3000000000 ].
	self assertRefused: 'The default of the field "limit" is wrong'
]

{ #category : 'tests' }
CELSchemaTest >> testWrongSchemaChangesNothing [
	"The first message and the constants would be right."

	schema enum: 'shop.Status' values: { ('OPEN' -> 1) }.
	schema message: 'shop.New' do: [ :order | order field: 'id' type: 'string' ].
	schema message: 'shop.Broken' do: [ :order | order field: 'id' type: 'shop.Nothing' ].
	self assertRefused: 'The type "shop.Nothing" of the field "id" is not declared'.
	self should: [ environment compile: 'shop.Status.OPEN' ] raise: CELTypeError.
	self should: [ environment variable: 'x' type: 'shop.New' ] raise: CELSignatureError
]

{ #category : 'tests' }
CELSchemaTest >> typeOf: aString [

	^ (environment compile: aString) type printString
]
