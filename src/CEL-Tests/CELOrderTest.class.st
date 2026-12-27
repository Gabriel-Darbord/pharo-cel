"
I test rules as a service would use them: two editions of one message, each in an environment of its own, and a rule that is compiled once and runs on a stream of objects. The objects are CELOrderExamples.
"
Class {
	#name : 'CELOrderTest',
	#superclass : 'TestCase',
	#instVars : [
		'first',
		'second'
	],
	#category : 'CEL-Tests-Tests',
	#package : 'CEL-Tests',
	#tag : 'Tests'
}

{ #category : 'tests' }
CELOrderTest >> environmentWith: aSchema [

	^ CELEnvironment extended
		  schema: aSchema;
		  container: 'shop';
		  variable: 'order' type: 'shop.Order';
		  yourself
]

{ #category : 'tests' }
CELOrderTest >> orders [
	"A stream of messages. The third one has a wrong value, and the status of the fourth one has no name in the first edition."

	^ {
		  CELOrderExample new.
		  (CELOrderExample new
			   limit: 0;
			   status: 1;
			   yourself).
		  (CELOrderExample new
			   limit: 'many';
			   yourself).
		  (CELOrderExample new
			   limit: 5;
			   status: 3;
			   yourself).
		  (CELOrderExample new
			   child: (CELOrderExample new limit: 7);
			   yourself) }
]

{ #category : 'tests' }
CELOrderTest >> resultsOf: aRule for: orders [

	^ orders collect: [ :each |
			  | result |
			  result := aRule resultWith: { ('order' -> each) }.
			  (result isKindOf: CELFailure)
				  ifTrue: [ result kind ]
				  ifFalse: [ result ] ]
]

{ #category : 'running' }
CELOrderTest >> setUp [

	super setUp.
	first := self environmentWith: CELOrderExample firstEdition.
	second := self environmentWith: CELOrderExample secondEdition
]

{ #category : 'tests' }
CELOrderTest >> testCostAndLimit [
	"The cost depends on what the rule reads, and the limit stops only the run that reaches it."

	| rule small large |
	rule := first compile: 'order.lines.exists(line, line == "tea")'.
	small := CELOrderExample new
		         lines: #( 'milk' );
		         yourself.
	large := CELOrderExample new
		         lines: (Array new: 100000 withAll: 'milk');
		         yourself.
	self assert: (rule evaluateWith: { ('order' -> small) }) cost < 30.
	first limit: 1000.
	self
		assert: (self resultsOf: rule for: {
					 small.
					 large.
					 small })
		equals: #( false limitExceeded false )
]

{ #category : 'tests' }
CELOrderTest >> testErrorInAnAccessor [

	| schema result |
	schema := CELProtobufSchema new.
	schema message: 'shop.Order' do: [ :order |
			order class: CELOrderExample.
			(order field: 'id' type: 'string') reader: [ :object | object secret ].
			(order field: 'child' type: 'shop.Order') writer: [ :object :value | object secret ] ].
	first := self environmentWith: schema.
	result := (first compile: 'order.id') resultWith: { ('order' -> CELOrderExample new) }.
	self assert: result kind equals: #functionError.
	self assert: result messageText equals: 'The field "id" could not be read'.
	result := (first compile: 'Order{child: order}') resultWith: { ('order' -> CELOrderExample new) }.
	self assert: result messageText equals: 'The field "child" could not be written'
]

{ #category : 'tests' }
CELOrderTest >> testEstimate [

	| rule |
	first
		sizeOf: 'order.lines' atMost: 10;
		sizeOf: 'order.lines.@items' atMost: 20.
	rule := first compile: 'order.lines.exists(line, line == "tea")'.
	self assert: rule estimatedCost isLimited.
	self assert: (rule evaluateWith: { ('order' -> (CELOrderExample new
				   lines: (Array new: 10 withAll: 'twenty letters here.');
				   yourself)) }) cost <= rule estimatedCost largest
]

{ #category : 'tests' }
CELOrderTest >> testExplanation [
	"The name of an enumeration, and what is set, are what somebody looks for."

	| lines |
	lines := ((first compile: 'order.status == Status.OPEN && Order{limit: 0} == order') explainWith:
		          { ('order' -> (CELOrderExample new
			            status: 1;
			            yourself)) }) text lines.
	self assert: (lines first endsWith: ': false').
	self assert: (lines anySatisfy: [ :each | each includesSubstring: 'shop.Order{status: 1 (OPEN)}' ]).
	self assert: (lines anySatisfy: [ :each | each includesSubstring: 'shop.Order{limit: 0}' ])
]

{ #category : 'tests' }
CELOrderTest >> testExplanationOfADefault [
	"A field that is not set gives a default, which looks like a value."

	| rule |
	rule := first compile: 'order.child.limit > 0 || order.limit > 0'.
	self assert: (rule explainWith: { ('order' -> (CELOrderExample new
				  limit: 0;
				  yourself)) }) text lines asArray equals: #( 'order.child.limit > 0 || order.limit > 0: false'
		   '  order.child.limit > 0: false' '    order.child.limit: 0 (not set)' '  order.limit > 0: false' '    order.limit: 0' )
]

{ #category : 'tests' }
CELOrderTest >> testNestedChange [
	"The rule reads the object each time."

	| order rule |
	rule := first compile: 'order.child.child.lines.exists(line, line == "tea")'.
	order := CELOrderExample new.
	order child: (CELOrderExample new
			 child: CELOrderExample new;
			 yourself).
	self deny: (rule valueWith: { ('order' -> order) }).
	order child child lines add: 'tea'.
	self assert: (rule valueWith: { ('order' -> order) }).
	order child child: nil.
	self deny: (rule valueWith: { ('order' -> order) })
]

{ #category : 'tests' }
CELOrderTest >> testNewObject [
	"A rule that writes a message gives an object of the class."

	| order |
	order := (first compile: 'Order{id: "a" + order.id, limit: 0, cash: 3, child: order, lines: ["tea"]}') valueWith:
		         { ('order' -> (CELOrderExample new
			           id: 'b';
			           yourself)) }.
	self assert: order class equals: CELOrderExample.
	self
		assert: {
				order id.
				order hasLimit.
				order cash.
				order card.
				order lines asArray.
				order child id }
		equals: {
				'ab'.
				true.
				3.
				nil.
				#( 'tea' ).
				'b' }
]

{ #category : 'tests' }
CELOrderTest >> testStreamOfMessages [
	"A bad value spoils its own answer only."

	| rule |
	rule := first compile: 'has(order.limit) ? order.limit : has(order.child.limit) ? order.child.limit : -1'.
	self assert: (self resultsOf: rule for: self orders) equals: #( -1 0 typeMismatch 5 7 ).
	self assert: (self resultsOf: rule for: self orders) equals: #( -1 0 typeMismatch 5 7 )
]

{ #category : 'tests' }
CELOrderTest >> testTwoEditions [
	"The environments share nothing, so a rule of one edition cannot see a field of the other one."

	| order rule |
	self should: [ first compile: 'order.note' ] raise: CELTypeError.
	rule := second compile: 'has(order.note)'.
	order := CELOrderExample new.
	self assert: (rule valueWith: { ('order' -> order) }) equals: false.
	order note: 'fragile'.
	self assert: (rule valueWith: { ('order' -> order) }).
	self assert: ((first compileUnchecked: 'order.note') resultWith: { ('order' -> order) }) kind equals: #noSuchField
]

{ #category : 'tests' }
CELOrderTest >> testUnknownEnumNumber [
	"The number stays, also if only the other edition has a name for it."

	self
		assert: (self resultsOf: (first compile: 'order.status in [Status.UNKNOWN, Status.OPEN, Status.CLOSED]') for: self orders)
		equals: #( true true true false true ).
	self should: [ first compile: 'order.status == Status.RETURNED' ] raise: CELTypeError.
	self
		assert: (self resultsOf: (second compile: 'order.status == Status.RETURNED') for: self orders)
		equals: #( false false false true false )
]
