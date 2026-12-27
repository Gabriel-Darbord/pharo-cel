"
I test what a rule reads from a message of Protobuf, and what it can write. My message `shop.Order` has a field of each kind. The messages are CELRecords, but some tests use objects of CELOrderExample.
"
Class {
	#name : 'CELProtobufTest',
	#superclass : 'TestCase',
	#instVars : [
		'environment',
		'fields'
	],
	#category : 'CEL-Tests-Tests',
	#package : 'CEL-Tests',
	#tag : 'Tests'
}

{ #category : 'tests' }
CELProtobufTest >> assert: aString failsWith: aSymbol [

	| result |
	result := self resultOf: aString.
	self assert: result isFailure description: [
			'{1} gives {2}' format: {
					aString.
					result } ].
	self assert: aString -> result kind equals: aString -> aSymbol
]

{ #category : 'tests' }
CELProtobufTest >> assert: aString gives: anObject [

	self assert: aString -> (self resultOf: aString) equals: aString -> anObject
]

{ #category : 'tests' }
CELProtobufTest >> declareFieldsOf: order [

	order
		field: 'id' type: 'string';
		optional: 'limit' type: 'int32';
		optional: 'size' type: 'int32' default: 10;
		field: 'status' type: 'shop.Status';
		field: 'weight' type: 'double';
		field: 'child' type: 'shop.Order';
		field: 'discount' type: 'google.protobuf.Int32Value';
		field: 'made' type: 'google.protobuf.Timestamp';
		field: 'data' type: 'google.protobuf.Value';
		field: 'extra' type: 'google.protobuf.Any';
		repeated: 'lines' type: 'string';
		repeated: 'children' type: 'shop.Order';
		map: 'parts' from: 'string' to: 'int32';
		oneof: 'payment' do: [
				order
					field: 'card' type: 'string';
					field: 'cash' type: 'int64' ]
]

{ #category : 'tests' }
CELProtobufTest >> order: associations [

	^ CELRecord type: 'shop.Order' fields: associations
]

{ #category : 'tests' }
CELProtobufTest >> resultOf: aString [

	^ (environment compile: aString) resultWith: {
			  ('order' -> (self order: fields)).
			  ('strict' -> (CELRecord type: 'shop.Strict' fields: {  })).
			  ('x' -> nil) }
]

{ #category : 'running' }
CELProtobufTest >> setUp [

	| schema |
	super setUp.
	fields := Dictionary new.
	schema := CELProtobufSchema new.
	schema enum: 'shop.Status' values: {
			('UNKNOWN' -> 0).
			('OPEN' -> 1) }.
	schema message: 'shop.Order' do: [ :order | self declareFieldsOf: order ].
	schema message: 'shop.Strict' do: [ :strict | strict required: 'id' type: 'string' ].
	environment := CELEnvironment extended.
	environment
		schema: schema;
		container: 'shop';
		variable: 'order' type: 'shop.Order';
		variable: 'strict' type: 'shop.Strict';
		variable: 'x' type: 'dyn'
]

{ #category : 'tests' }
CELProtobufTest >> testAbsentIsNotZero [

	self
		assert: '[has(order.id), has(order.limit), has(order.size), has(order.status), has(order.weight)]'
		gives: #( false false false false false ).
	self assert: '[order.id == "", order.limit == 0, order.size == 10, order.status == 0]' gives: #( true true true true ).
	fields
		at: 'limit' put: 0;
		at: 'size' put: 0;
		at: 'id' put: '';
		at: 'status' put: 0;
		at: 'weight' put: 0.0.
	self
		assert: '[has(order.id), has(order.limit), has(order.size), has(order.status), has(order.weight)]'
		gives: #( false true true false false ).
	self assert: '[order.limit, order.size]' gives: #( 0 0 )
]

{ #category : 'tests' }
CELProtobufTest >> testEnumerations [

	fields at: 'status' put: 1.
	self assert: 'order.status == Status.OPEN && order.status + 1 == 2' gives: true.
	self assert: 'Order{status: Status.OPEN}' gives: (self order: { ('status' -> 1) }).
	fields at: 'status' put: 77.
	self assert: 'has(order.status) && order.status != Status.OPEN ? order.status : 0' gives: 77.
	self assert: 'Order{status: 77}' gives: (self order: { ('status' -> 77) }).
	self assert: 'Order{status: 2147483648}' failsWith: #overflow.
	self should: [ self resultOf: 'Order{status: "OPEN"}' ] raise: CELTypeError
]

{ #category : 'tests' }
CELProtobufTest >> testEquality [

	self assert: 'order == Order{}' gives: true.
	fields at: 'limit' put: 0.
	self
		assert: '[order == Order{}, order == Order{limit: 0}, order != Order{limit: 1}, order == Order{limit: 0, id: ""}]'
		gives: #( false true true true ).
	self assert: 'Order{lines: ["a", "b"], parts: {"c": 1, "d": 2}} == Order{parts: {"d": 2, "c": 1}, lines: ["a", "b"]}' gives: true.
	self assert: 'Order{lines: ["a", "b"]} == Order{lines: ["b", "a"]}' gives: false.
	self assert: 'dyn(order) == dyn(strict)' gives: false.
	self assert: 'Order{weight: 0.0 / 0.0} == Order{weight: 0.0 / 0.0}' gives: false.
	self assert: 'order in [Order{}, Order{limit: 0}]' gives: true
]

{ #category : 'tests' }
CELProtobufTest >> testFieldWrittenTwice [
	"The specification makes it an error. The type checker finds it, and a rule that nobody checked fails."

	self should: [ environment compile: 'Order{id: "a", limit: 1, id: "b"}' ] raise: CELTypeError.
	self assert: ((environment compileUnchecked: 'Order{id: "a", limit: 1, id: "b"}') resultWith: {  }) kind equals: #repeatedKey
]

{ #category : 'tests' }
CELProtobufTest >> testKindsOfMistakes [
	"A type that is not known, a field that is not known, a field that is not set and a wrong value are four things."

	| failure |
	self should: [ self resultOf: 'order.color' ] raise: CELTypeError.
	self should: [ self resultOf: 'Color{}' ] raise: CELTypeError.
	self assert: 'dyn(order).color' failsWith: #noSuchField.
	self assert: 'has(dyn(order).color)' failsWith: #noSuchField.
	self assert: 'order.extra' failsWith: #noSuchField.
	self assert: 'has(order.extra)' gives: false.
	self assert: 'Order{limit: dyn("a")}' failsWith: #typeMismatch.
	self assert: 'Order{extra: google.protobuf.Any{type_url: "x/shop.Color"}}' failsWith: #unknownType.
	fields at: 'color' put: 'red'.
	failure := self resultOf: 'order.id'.
	self assert: failure kind equals: #noSuchField.
	self assert: failure messageText equals: 'The type "shop.Order" has no field "color"'
]

{ #category : 'tests' }
CELProtobufTest >> testLiteralBecomesARecord [

	self
		assert:
		'Order{id: "a", limit: 0, status: 0, child: Order{size: 1}, lines: ["b"], parts: {"c": 1}, made: timestamp(0), data: [1]}'
		gives: (self order: {
					 ('id' -> 'a').
					 ('limit' -> 0).
					 ('child' -> (self order: { ('size' -> 1) })).
					 ('lines' -> #( 'b' )).
					 ('parts' -> { ('c' -> 1) } asDictionary).
					 ('made' -> (DateAndTime fromUnixTime: 0)).
					 ('data' -> #( 1.0 )) })
]

{ #category : 'tests' }
CELProtobufTest >> testMistakeThatNobodyNeeds [
	"The logical operators do not need the wrong value."

	self assert: 'false && Order{lines: ["a", x]} == Order{}' gives: false.
	self assert: 'Order{lines: ["a", x]} == Order{} && false' gives: false.
	self assert: 'Order{parts: {"a": x}} == Order{} || true' gives: true.
	self assert: 'Order{lines: ["a", x]}' failsWith: #typeMismatch.
	self assert: (self resultOf: 'Order{id: "a", lines: ["a", x]}') position equals: 23
]

{ #category : 'tests' }
CELProtobufTest >> testNegativeZeroIsNotTheDefault [
	"Protobuf compares the bits."

	fields at: 'weight' put: 0.0 negated.
	self assert: 'has(order.weight)' gives: true.
	self assert: 'has(Order{weight: -0.0}.weight)' gives: true
]

{ #category : 'tests' }
CELProtobufTest >> testNullInALiteral [
	"Null leaves a message out, and is a value of JSON. A scalar and a collection cannot be null."

	self assert: 'Order{child: null, discount: null, made: null}' gives: (self order: {  }).
	self assert: '[has(Order{data: null}.data), Order{data: null}.data == null]' gives: #( true true ).
	self assert: '[has(Order{extra: null}.extra), Order{extra: null}.extra == null]' gives: #( true true ).
	#( 'Order{limit: x}' 'Order{lines: x}' 'Order{parts: x}' 'Order{card: x}' ) do: [ :each |
		self assert: each failsWith: #typeMismatch ].
	self assert: 'Order{children: [Order{id: "a"}, x]}.children.size()' gives: 1
]

{ #category : 'tests' }
CELProtobufTest >> testOneFieldOfAGroup [

	self assert: '[has(order.card), has(order.cash)]' gives: #( false false ).
	fields at: 'cash' put: 0.
	self assert: '[has(order.card), has(order.cash)]' gives: #( false true ).
	self assert: 'order.card' gives: ''
]

{ #category : 'tests' }
CELProtobufTest >> testOptionalSelection [

	self
		assert: '[order.?limit.hasValue(), order.?child.?limit.hasValue(), order.?size.orValue(3) == 3]'
		gives: #( false false true ).
	fields at: 'child' put: (self order: { ('limit' -> 0) }).
	self assert: 'order.?child.?limit.orValue(5)' gives: 0.
	self assert: 'Order{?limit: order.?limit, ?size: optional.of(3)}' gives: (self order: { ('size' -> 3) }).
	self
		assert: '[optional.ofNonZeroValue(Order{}).hasValue(), optional.ofNonZeroValue(Order{limit: 0}).hasValue()]'
		gives: #( false true )
]

{ #category : 'tests' }
CELProtobufTest >> testPlacesOfMistakes [
	"The position is that of the value, or that of the name for an unknown field."

	self assert: (self resultOf: 'Order{id: "a", limit: 3000000000}') position equals: 23.
	[ environment compile: 'Order{id: "a", color: 3}' ]
		on: CELTypeError
		do: [ :error | ^ self assert: error position equals: 16 ].
	self fail
]

{ #category : 'tests' }
CELProtobufTest >> testPresenceOfCollections [

	self assert: '[has(order.lines), has(order.parts)]' gives: #( false false ).
	fields
		at: 'lines' put: #(  );
		at: 'parts' put: Dictionary new.
	self assert: '[has(order.lines), has(order.parts)]' gives: #( false false ).
	fields
		at: 'lines' put: #( '' );
		at: 'parts' put: { ('a' -> 0) } asDictionary.
	self assert: '[has(order.lines), has(order.parts), has(order.parts.a), has(order.parts.b)]' gives: #( true true true false )
]

{ #category : 'tests' }
CELProtobufTest >> testPresenceOfMessages [

	self assert: '[has(order.child), has(order.discount), has(order.made), has(order.data)]' gives: #( false false false false ).
	self assert: 'order.child.child.limit' gives: 0.
	self assert: 'order.discount == null && order.data == null && order.made == timestamp(0)' gives: true.
	self assert: 'order.child == Order{}' gives: true.
	fields
		at: 'child' put: (self order: {  });
		at: 'discount' put: 0;
		at: 'made' put: (DateAndTime fromUnixTime: 0).
	self assert: '[has(order.child), has(order.discount), has(order.made), has(order.child.child)]' gives: #( true true true false ).
	self assert: 'order.discount == 0' gives: true
]

{ #category : 'tests' }
CELProtobufTest >> testRecordsOfSmallAndLargeMessages [
	"A message with few fields looks for a name in another way than one with many."

	#( 0 1 8 9 20 ) do: [ :size |
			| names rule fields |
			names := (1 to: size) collect: [ :index | 'field' , index printString ].
			rule := (CELEnvironment new schema: (CELProtobufSchema new
					          message: 'test.Sized' do: [ :message | names do: [ :name | message field: name type: 'int32' ] ];
					          yourself))
				        variable: 'm' type: 'test.Sized';
				        compile: 'm == m'.
			fields := (names collect: [ :name | name copy -> 1 ]) asDictionary.
			self assert: (rule valueWith: { 'm' -> (CELRecord type: 'test.Sized' fields: fields) }).
			fields at: 'fielt1' put: 1.
			self
				should: [ rule valueWith: { 'm' -> (CELRecord type: 'test.Sized' fields: fields) } ]
				raise: CELEvaluationError
				withExceptionDo: [ :error | self assert: error kind equals: #noSuchField ] ]
]

{ #category : 'tests' }
CELProtobufTest >> testRequiredField [
	"It can be read, but Protobuf cannot write the message."

	self assert: '[has(strict.id), strict.id == ""]' gives: #( false true ).
	self assert: 'Order{extra: strict}' failsWith: #invalidArgument.
	self assert: 'Order{data: strict}' failsWith: #invalidArgument.
	self assert: 'Order{extra: Strict{id: ""}}.extra.id' gives: ''
]

{ #category : 'tests' }
CELProtobufTest >> testResultCanBeReadAgain [
	"What one rule writes, another one can read."

	fields addAll: (self resultOf: 'Order{limit: 0, child: Order{size: 1}, extra: Order{id: "a"}, data: {"a": 1u}}') fields.
	self assert: 'order == Order{limit: 0, child: Order{size: 1}, extra: Order{id: "a"}, data: {"a": 1.0}}' gives: true
]

{ #category : 'tests' }
CELProtobufTest >> testTimesInJSON [
	"Protobuf writes 0, 3, 6 or 9 digits after the point for a field of a message."

	self assert: 'Order{data: Order{made: timestamp("2023-01-01T00:00:00.5Z")}}.data.made' gives: '2023-01-01T00:00:00.500Z'.
	self assert: 'Order{data: Order{made: timestamp("2023-01-01T00:00:00.0005Z")}}.data.made' gives: '2023-01-01T00:00:00.000500Z'.
	self assert: 'Order{data: Order{made: timestamp(0)}}.data.made' gives: '1970-01-01T00:00:00Z'
]

{ #category : 'tests' }
CELProtobufTest >> testTwoFieldsOfAGroup [
	"No message of Protobuf can be so. Nobody knows which one was meant."

	fields
		at: 'cash' put: 0;
		at: 'card' put: 'a'.
	#( 'order.card' 'order.cash' 'has(order.card)' 'has(order.cash)' 'order.?card.hasValue()' 'order == Order{}' 'Order{card: "a", cash: 0}'
	   'Order{cash: 0, ?card: optional.of("")}' ) do: [ :each | self assert: each failsWith: #invalidArgument ].
	self assert: 'order.limit' gives: 0.
	self assert: 'Order{cash: 0, ?card: optional.none()}.cash' gives: 0
]

{ #category : 'tests' }
CELProtobufTest >> testUnknownFieldsCount [

	| one other |
	environment
		variable: 'a' type: 'shop.Order';
		variable: 'b' type: 'shop.Order'.
	one := (self order: {  })
		       unknownFields: #[ 8 1 ];
		       yourself.
	other := (self order: {  })
		         unknownFields: #[ 8 2 ];
		         yourself.
	self
		assert: ((environment compile: '[a == a, a == b, a == Order{}]') valueWith: {
					 ('a' -> one).
					 ('b' -> other) })
		equals: #( true false false )
]

{ #category : 'tests' }
CELProtobufTest >> testWrongKindOfValue [
	"The program gave something that the field cannot have."

	fields
		at: 'limit' put: 'many';
		at: 'lines' put: #( 'a' 1 );
		at: 'parts' put: 3;
		at: 'child' put: (CELRecord type: 'shop.Strict' fields: {  });
		at: 'size' put: 3000000000.
	#( 'order.limit' 'order.lines' 'order.parts' 'has(order.parts)' 'order.child' 'order.child.limit' ) do: [ :each |
		self assert: each failsWith: #typeMismatch ].
	self assert: 'order.size' failsWith: #overflow.
	self
		assert: (self resultOf: 'order.limit') messageText
		equals: 'The field "limit" is of type "string", but was declared as "int"'
]
