"
I test `google.protobuf.Any`: the block of the application reads the bytes, and what comes out of it is checked. In my tests the bytes of a `shop.Note` are only its text.
"
Class {
	#name : 'CELAnyTest',
	#superclass : 'TestCase',
	#instVars : [
		'schema',
		'environment',
		'asked'
	],
	#category : 'CEL-Tests-Tests',
	#package : 'CEL-Tests',
	#tag : 'Tests'
}

{ #category : 'tests' }
CELAnyTest >> messageIn: any [

	any typeName = 'shop.Note' ifTrue: [ ^ CELRecord type: 'shop.Note' fields: { ('text' -> any bytes utf8Decoded) } ].
	any typeName = 'google.protobuf.Int64Value' ifTrue: [ ^ any bytes first ].
	any typeName = 'shop.Box' ifTrue: [ ^ 'no box' ].
	^ nil
]

{ #category : 'tests' }
CELAnyTest >> note: aString [

	^ CELAny typeUrl: 'type.googleapis.com/shop.Note' bytes: aString utf8Encoded
]

{ #category : 'tests' }
CELAnyTest >> resultOf: aString for: aType with: anObject [
	"Answer the CELResult of a rule on the variable `many`."

	environment variable: 'many' type: aType.
	^ (environment compile: aString) evaluateWith: { ('many' -> anObject) }
]

{ #category : 'tests' }
CELAnyTest >> resultOf: aString with: anAny [

	^ (environment compile: aString) resultWith: {
			  ('any' -> anAny).
			  ('box' -> (CELRecord type: 'shop.Box' fields: {
					    ('any' -> anAny).
					    ('list' -> { anAny }) })) }
]

{ #category : 'running' }
CELAnyTest >> setUp [

	super setUp.
	asked := OrderedCollection new.
	schema := CELProtobufSchema new.
	schema message: 'shop.Note' do: [ :note | note field: 'text' type: 'string' ].
	schema message: 'shop.Box' do: [ :box |
			box
				field: 'any' type: 'google.protobuf.Any';
				repeated: 'list' type: 'google.protobuf.Any' ].
	schema unpack: [ :any |
			asked add: any typeName.
			self messageIn: any ].
	environment := CELEnvironment extended.
	environment
		schema: schema;
		container: 'shop';
		variable: 'box' type: 'shop.Box';
		variable: 'any' type: 'google.protobuf.Any'
]

{ #category : 'tests' }
CELAnyTest >> testCostInAListIsWithinTheEstimate [
	"Each element is converted once, however often a rule reads it."

	| numbers bytes |
	numbers := CELAny holding: (1 to: 1000) asArray named: 'google.protobuf.ListValue'.
	bytes := self note: (String new: 1000 withAll: $a).
	{
		('list<google.protobuf.Any>' -> '[1, 2, 3].all(i, many[0].size() > 0)' -> { numbers }).
		('list<list<google.protobuf.Any>>' -> '[1, 2, 3].all(i, many[0][0].size() > 0)' -> { { numbers } }).
		('map<string, google.protobuf.Any>' -> '[1, 2, 3].all(i, many.a.size() > 0)' -> { ('a' -> numbers) } asDictionary).
		('list<google.protobuf.Any>' -> '[1, 2, 3].all(i, type(many[0]) == Note)' -> { bytes }) } do: [ :each |
			| result estimate |
			result := self resultOf: each key value for: each key key with: each value.
			estimate := (environment compile: each key value) estimatedCost.
			self assert: result value.
			self assert: estimate isLimited.
			self assert: result cost <= estimate largest ].
	self assert: asked asArray equals: #( 'shop.Note' )
]

{ #category : 'tests' }
CELAnyTest >> testCostOfAFieldIsWithoutLimit [
	"An object of the program gives a new message each time."

	(environment objectTypeFor: Association) field: 'value' type: 'google.protobuf.Any'.
	environment
		variable: 'pair' type: Association;
		function: 'packed() -> google.protobuf.Any' do: [ self note: 'hi' ].
	self deny: (environment compile: 'pair.value == 1') estimatedCost isLimited.
	self deny: (environment compile: 'packed() == 1') estimatedCost isLimited
]

{ #category : 'tests' }
CELAnyTest >> testEquality [
	"Two different texts of bytes can be the same message. If nobody can read them, the bytes decide. The address counts."

	self assert: (self resultOf: 'box.any == any && box != Box{}' with: (self note: 'hi')).
	self
		assert: (self
				 resultOf: '[box == Box{any: Note{text: "hi"}, list: [Note{text: "hi"}]}, box == Box{any: Note{text: "hi"}}]'
				 with: (self note: 'hi'))
		equals: #( true false ).
	self deny: (self resultOf: 'box == Box{any: 1, list: [1]}' with: (CELAny holding: 1 named: 'google.protobuf.Int32Value')).
	self deny: (self resultOf: 'box == Box{}' with: (CELAny typeUrl: 'x/shop.Color' bytes: #[  ])).
	self assert: (self resultOf: 'box == box' with: (CELAny typeUrl: 'x/shop.Color' bytes: #[ 1 ]))
]

{ #category : 'tests' }
CELAnyTest >> testErrorInTheBlock [

	| failure |
	failure := self resultOf: 'any.text' with: (CELAny typeUrl: 'x/shop.Note' bytes: nil).
	self assert: failure isFailure.
	failure := self resultOf: 'any' with: (CELAny typeUrl: 'x/google.protobuf.Int64Value' bytes: #[  ]).
	self assert: failure kind equals: #functionError.
	self assert: failure cause isNotNil
]

{ #category : 'tests' }
CELAnyTest >> testEveryReadingCosts [
	"The block is asked each time, so the bytes are charged each time."

	| rule once twice |
	rule := environment compile: 'box.any.text'.
	once := (rule evaluateWith:
		         { ('box' -> (CELRecord type: 'shop.Box' fields: { ('any' -> (self note: (String new: 1000 withAll: $a))) })) }) cost.
	rule := environment compile: '[box.any.text, box.any.text]'.
	twice := (rule evaluateWith:
		          { ('box' -> (CELRecord type: 'shop.Box' fields: { ('any' -> (self note: (String new: 1000 withAll: $a))) })) }) cost.
	self assert: once > 100.
	self assert: twice > (2 * once - 1)
]

{ #category : 'tests' }
CELAnyTest >> testMessageOfTheApplicationWithoutBytes [
	"What the application holds in a CELAny is converted like any other value of it, and nobody is asked to read bytes."

	| held |
	held := CELAny holding: (CELRecord type: 'shop.Note' fields: { ('text' -> 'hi') }) named: 'shop.Note'.
	self assert: (self resultOf: '[any.text, box.any.text, box.list[0].text]' with: held) equals: #( 'hi' 'hi' 'hi' ).
	self assert: (self resultOf: 'type(any) == Note && type(box.any) == Note' with: held).
	self assert: (self resultOf: 'any == Note{text: "hi"} && box == Box{any: Note{text: "hi"}, list: [any]}' with: held).
	self assertEmpty: asked.
	self assert:
		(self resultOf: 'type(any) == uint && type(box.any) == uint' with: (CELAny holding: 3 named: 'google.protobuf.UInt64Value'))
]

{ #category : 'tests' }
CELAnyTest >> testNothingIsReadWithoutNeed [
	"To ask whether the field is set, or to compare the same bytes, needs no message."

	self assert: (self resultOf: 'has(box.any) && box == box' with: (self note: 'hi')).
	self assertEmpty: asked.
	self resultOf: 'box.any.text' with: (self note: 'hi').
	self assert: asked asArray equals: #( 'shop.Note' )
]

{ #category : 'tests' }
CELAnyTest >> testReadAMessage [

	self assert: (self resultOf: '[any.text, box.any.text, box.list[0].text]' with: (self note: 'hi')) equals: #( 'hi' 'hi' 'hi' ).
	self assert: (self resultOf: 'type(any) == Note && any == Note{text: "hi"}' with: (self note: 'hi')).
	self
		assert: (self resultOf: 'any + 1' with: (CELAny typeUrl: 'type.googleapis.com/google.protobuf.Int64Value' bytes: #[ 4 ]))
		equals: 5
]

{ #category : 'tests' }
CELAnyTest >> testUnreadableMessageInAList [
	"It is an error only for a rule that needs it. The program never gets a list with a CELFailure in it."

	| many |
	many := {
		        (self note: 'hi').
		        (CELAny typeUrl: 'x/shop.Color' bytes: #[ 1 ]) }.
	#( 'many.size() == 2' 'many[0].text == "hi"' 'many.exists(m, type(m) == Note)' 'many[1] == 1 || true' ) do: [ :rule |
		self assert: (self resultOf: rule for: 'list<google.protobuf.Any>' with: many) value ].
	#( 'many[1]' 'many' '{"a": many}' 'many.all(m, type(m) == Note)' ) do: [ :rule |
		self assert: (self resultOf: rule for: 'list<google.protobuf.Any>' with: many) result kind equals: #unknownType ].
	many := {
		        ('a' -> many first).
		        ('b' -> many last) } asDictionary.
	self assert: (self resultOf: 'many.a.text == "hi" && has(many.b)' for: 'map<string, google.protobuf.Any>' with: many) value.
	self assert: (self resultOf: 'many.b' for: 'map<string, google.protobuf.Any>' with: many) result kind equals: #unknownType
]

{ #category : 'tests' }
CELAnyTest >> testValuesInAnAny [

	self assert: (self resultOf: '[Box{any: 1}.any, Box{any: 1u}.any, Box{any: "a"}.any, Box{any: [1]}.any]' with: nil) equals: {
			1.
			1.
			'a'.
			#( 1.0 ) }.
	self assert: (self resultOf: 'type(Box{any: 1u}.any) == uint' with: nil).
	self assert: (self resultOf: 'Box{any: type(1)}' with: nil) kind equals: #typeMismatch
]

{ #category : 'tests' }
CELAnyTest >> testWhatCannotBeRead [

	self assert: (self resultOf: 'any' with: (CELAny typeUrl: 'x/shop.Color' bytes: #[  ])) kind equals: #unknownType.
	self assertEmpty: asked.
	schema := CELProtobufSchema new.
	schema message: 'shop.Color' do: [ :color | color field: 'red' type: 'int32' ].
	environment schema: schema.
	self
		assert: (self resultOf: 'any' with: (CELAny typeUrl: 'x/shop.Color' bytes: #[  ])) messageText
		equals: 'Nothing can read the "shop.Color" in "google.protobuf.Any"'
]

{ #category : 'tests' }
CELAnyTest >> testWrongAnswerOfTheBlock [
	"The block answered a text for a `shop.Box`."

	self assert: (self resultOf: 'any' with: (CELAny typeUrl: 'x/shop.Box' bytes: #[  ])) kind equals: #typeMismatch
]

{ #category : 'tests' }
CELAnyTest >> testWrongMessageOfTheApplicationWithoutBytes [

	| box |
	box := CELRecord type: 'shop.Box' fields: #(  ).
	#( 'any' 'box.any' ) do: [ :rule |
			self assert: (self resultOf: rule with: (CELAny holding: box named: 'shop.Note')) kind equals: #typeMismatch.
			self assert: (self resultOf: rule with: (CELAny holding: box named: 'shop.Color')) kind equals: #unknownType ]
]
