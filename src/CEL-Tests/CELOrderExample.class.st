"
I am a message as a generator of classes for Protobuf could write it: an accessor for each field, a default where nothing is set, and `hasLimit` to know the difference. I know nothing of rules. My class has the two editions of my definition.
```smalltalk
rule := CELEnvironment new
	        schema: CELOrderExample firstEdition;
	        container: 'shop';
	        variable: 'order' type: 'shop.Order';
	        compile: 'has(order.limit) ? order.limit > 0 : order.status == Status.OPEN'.
rule valueWith: { 'order' -> (CELOrderExample new limit: 0; yourself) }. ""false""
rule valueWith: { 'order' -> (CELOrderExample new status: 1; yourself) } ""true""
```
"
Class {
	#name : 'CELOrderExample',
	#superclass : 'Object',
	#instVars : [
		'id',
		'limit',
		'status',
		'card',
		'cash',
		'lines',
		'child',
		'note'
	],
	#category : 'CEL-Tests-Examples',
	#package : 'CEL-Tests',
	#tag : 'Examples'
}

{ #category : 'private' }
CELOrderExample class >> declareFieldsOf: order [
	"The accessors have the usual names. Only the limit has a default that says nothing about its presence."

	order
		class: self;
		field: 'id' type: 'string'.
	(order optional: 'limit' type: 'int32') tester: #hasLimit.
	order field: 'status' type: 'shop.Status'.
	order oneof: 'payment' do: [
			order
				field: 'card' type: 'string';
				field: 'cash' type: 'int64' ].
	order
		repeated: 'lines' type: 'string';
		field: 'child' type: 'shop.Order'
]

{ #category : 'schemas' }
CELOrderExample class >> firstEdition [

	| schema |
	schema := CELProtobufSchema new.
	schema enum: 'shop.Status' values: {
			('UNKNOWN' -> 0).
			('OPEN' -> 1).
			('CLOSED' -> 2) }.
	schema message: 'shop.Order' do: [ :order | self declareFieldsOf: order ].
	^ schema
]

{ #category : 'schemas' }
CELOrderExample class >> secondEdition [
	"A status has one more name, and an order has a note."

	| schema |
	schema := CELProtobufSchema new.
	schema enum: 'shop.Status' values: {
			('UNKNOWN' -> 0).
			('OPEN' -> 1).
			('CLOSED' -> 2).
			('RETURNED' -> 3) }.
	schema message: 'shop.Order' do: [ :order |
			self declareFieldsOf: order.
			order field: 'note' type: 'string' ].
	^ schema
]

{ #category : 'accessing' }
CELOrderExample >> card [

	^ card
]

{ #category : 'accessing' }
CELOrderExample >> card: anObject [
	"Only one kind of payment is there."

	cash := nil.
	card := anObject
]

{ #category : 'accessing' }
CELOrderExample >> cash [

	^ cash
]

{ #category : 'accessing' }
CELOrderExample >> cash: anObject [

	card := nil.
	cash := anObject
]

{ #category : 'accessing' }
CELOrderExample >> child [

	^ child
]

{ #category : 'accessing' }
CELOrderExample >> child: anObject [

	child := anObject
]

{ #category : 'accessing' }
CELOrderExample >> hasLimit [

	^ limit isNotNil
]

{ #category : 'accessing' }
CELOrderExample >> id [

	^ id
]

{ #category : 'accessing' }
CELOrderExample >> id: anObject [

	id := anObject
]

{ #category : 'initialization' }
CELOrderExample >> initialize [

	super initialize.
	id := ''.
	status := 0.
	lines := OrderedCollection new.
	note := ''
]

{ #category : 'accessing' }
CELOrderExample >> limit [
	"The default if nothing is set. See #hasLimit."

	^ limit ifNil: [ 0 ]
]

{ #category : 'accessing' }
CELOrderExample >> limit: anObject [

	limit := anObject
]

{ #category : 'accessing' }
CELOrderExample >> lines [

	^ lines
]

{ #category : 'accessing' }
CELOrderExample >> lines: anObject [

	lines := anObject
]

{ #category : 'accessing' }
CELOrderExample >> note [

	^ note
]

{ #category : 'accessing' }
CELOrderExample >> note: anObject [

	note := anObject
]

{ #category : 'accessing' }
CELOrderExample >> status [

	^ status
]

{ #category : 'accessing' }
CELOrderExample >> status: anObject [

	status := anObject
]
