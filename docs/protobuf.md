# Protobuf

CEL was made for messages of Protobuf. A rule can read such messages, compare them and write new ones, and the type checker knows their fields.

This library is not a Protobuf library, and needs none. It reads no `.proto` file and no bytes. Your program says which messages there are, and how to read them. What says this is called an adapter here. It is a `CELProtobufSchema`.

## Say which messages there are

```smalltalk
schema := CELProtobufSchema new.
schema enum: 'shop.Status' values: { 'UNKNOWN' -> 0. 'OPEN' -> 1 }.
schema message: 'shop.Order.Line' do: [ :line |
	line
		field: 'name' type: 'string';
		optional: 'count' type: 'int32' default: 1 ].
schema message: 'shop.Order' do: [ :order |
	order
		field: 'id' type: 'string';
		optional: 'limit' type: 'int32';
		field: 'status' type: 'shop.Status';
		field: 'parent' type: 'shop.Order';
		field: 'created' type: 'google.protobuf.Timestamp';
		repeated: 'lines' type: 'shop.Order.Line';
		map: 'labels' from: 'string' to: 'int32';
		oneof: 'payment' do: [
			order
				field: 'card' type: 'string';
				field: 'cash' type: 'int64' ] ].
environment := CELEnvironment extended.
environment
	schema: schema;
	container: 'shop';
	variable: 'order' type: 'shop.Order'.
```

- All names are full names, with the package. The `container:` is the package in which a rule looks for a short name.
- `field:type:` is a field of proto3 without `optional`. It is set when its value is not zero or empty.
- `optional:type:` is a field that knows whether somebody set it. All fields of proto2 are so, and those of proto3 with `optional`. `optional:type:default:` gives it a default.
- `required:type:` is a field of proto2 that must be there.
- A group of proto2 is a field, with the message of the group as its type.
- A message can have fields of its own type, and of a type that comes later in the schema.
- An environment takes all of a schema or nothing. A type that is missing is an error at once, and has the name of the type.

One `.proto` file often imports another one. Put the messages of both into one schema, or give the environment the schema of the imported file first.

## Give a message to a rule

A `CELRecord` is a message as plain data: the name of its type, and the fields that are set.

```smalltalk
record := CELRecord type: 'shop.Order' fields: {
	'limit' -> 0.
	'status' -> 1.
	'lines' -> { CELRecord type: 'shop.Order.Line' fields: { 'name' -> 'tea' } } }.
rule := environment compile: 'has(order.limit) && order.status == Status.OPEN && order.lines.all(l, l.count > 0)'.
rule valueWith: { 'order' -> record }. "true"
```

If your messages are objects of a class, name the class. This class is `CELOrderExample` in the tests. It knows nothing of rules.

```smalltalk
objects := CELProtobufSchema new.
objects message: 'shop.Order' do: [ :order |
	order
		class: CELOrderExample;
		field: 'id' type: 'string'.
	(order optional: 'limit' type: 'int32') tester: #hasLimit.
	(order repeated: 'items' type: 'string')
		reader: #lines;
		writer: #lines: ].
forObjects := CELEnvironment extended.
forObjects
	schema: objects;
	container: 'shop';
	variable: 'order' type: 'shop.Order'.
tea := CELOrderExample new id: 'a'; limit: 0; lines: #( 'tea' ); yourself.
(forObjects compile: 'has(order.limit) && "tea" in order.items') valueWith: { 'order' -> tea }. "true"
```

- A field `unit_price` is read with `unitPrice` and written with `unitPrice:`. `reader:` and `writer:` say another message or a block.
- A field that reads as `nil` is not set. If the accessor gives a default instead, `tester:` says how to ask whether the field is set.
- A rule sends only these messages. It cannot name a class.

Compile a rule once, and evaluate it for each message. A wrong message spoils its own answer only.

## Fill the schema from your Protobuf library

A Protobuf library knows the messages already. So the adapter is a loop over its descriptors. Here the descriptors are dictionaries.

```smalltalk
descriptors := STONJSON fromString: '[
	{"name": "bank.Payment", "fields": [
		{"name": "amount", "type": "int64", "label": "optional"},
		{"name": "notes", "type": "string", "label": "repeated"},
		{"name": "from", "type": "bank.Account", "label": "implicit"}]},
	{"name": "bank.Account", "fields": [
		{"name": "owner", "type": "string", "label": "implicit"}]}]'.
bank := CELProtobufSchema new.
descriptors do: [ :descriptor |
	bank message: (descriptor at: 'name') do: [ :message |
		(descriptor at: 'fields') do: [ :field |
			| name type label |
			name := field at: 'name'.
			type := field at: 'type'.
			label := field at: 'label'.
			label = 'repeated' ifTrue: [ message repeated: name type: type ].
			label = 'optional' ifTrue: [ message optional: name type: type ].
			label = 'implicit' ifTrue: [ message field: name type: type ] ] ] ].
payments := CELEnvironment extended.
payments
	schema: bank;
	variable: 'payment' type: 'bank.Payment'.
(payments compile: 'payment.amount < 100 || payment.from.owner == "Ada"') type. "bool"
```

Two projects can give you the messages:

- [protobuf-smalltalk](https://github.com/jvdsandt/protobuf-smalltalk) has classes for messages, with an accessor for each field. It gives the objects, and `class:` names their class.
- [PharoProtoBuf](https://github.com/NicolasAnquetil/PharoProtoBuf) reads and writes the fields of a message. It plans to read schemas and to generate classes. Until then, put the fields into a `CELRecord`.

This library does not do their work, and changes nothing in them.

## What is set, and what is not

A field that is not set gives its default. `has` tells the difference.

```smalltalk
empty := { 'order' -> (CELRecord type: 'shop.Order' fields: {  }) }.
(environment compile: '[has(order.limit), order.limit == 0]') valueWith: empty. "#(false true)"
(environment compile: 'order.parent.parent.id') valueWith: empty. "''"
(environment compile: 'order.?limit.orValue(10)') valueWith: empty. "10"
(environment compile: 'has(order.limit) && !has(order.id)') valueWith: { 'order' -> record }. "true"
```

| Field that is not set | What a rule reads |
| --- | --- |
| A number, a text, bytes, a `bool` | zero, empty or `false`, or the default of the definition |
| An enumeration | the number of its default |
| A message | an empty message |
| `Int32Value` and the other wrappers, `Value` | `null` |
| `Timestamp`, `Duration` | the start of 1970, a duration of zero |
| `google.protobuf.Any` | the error `noSuchField`: there is no message to read |
| A list, a map | an empty one |

An enumeration is an `int` for a rule. `Status.OPEN` is `1`. A number without a name stays as it is, so a rule can read what a newer program wrote.

## Write a message

```smalltalk
written := (environment compile: 'Order{id: "b", limit: 0, lines: [Order.Line{name: "tea"}], cash: 3}') valueWith: empty.
written at: 'limit' ifAbsent: [ nil ]. "0"
```

The result is a `CELRecord`, or an object of your class if the message names one. The class needs `new` and the messages that write the fields.

A rule cannot write one field twice, or two fields of one `oneof`.

Two messages are equal when they have the same type and the same fields. A field that is set to zero is not equal to one that is not set, if the field knows the difference. As in Protobuf, `NaN` is not equal to itself, so a message with it is not either.

## Messages in an Any

A `google.protobuf.Any` holds the bytes of a message, and the name of its type. This library cannot read the bytes. Your program gives a block that does it. The type must be in the schema.

```smalltalk
schema unpack: [ :any |
	any typeName = 'shop.Order.Line' ifTrue: [
		CELRecord type: 'shop.Order.Line' fields: { 'name' -> any bytes utf8Decoded } ] ].
boxes := CELEnvironment extended.
boxes
	schema: schema;
	variable: 'box' type: 'google.protobuf.Any'.
rule := boxes compile: 'type(box) == shop.Order.Line && box.name == "tea"'.
rule valueWith: { 'box' -> (CELAny typeUrl: 'type.googleapis.com/shop.Order.Line' bytes: 'tea' utf8Encoded) }. "true"
```

Here the bytes are only a text. In your program, the block calls your Protobuf library. It is called only when a rule reads the message, and it answers `nil` for a type that it does not know.

A variable can also be a list or a map of them, such as `list<google.protobuf.Any>`. When a rule reads this variable for the first time, the block is called once for each message in it. A message that nobody can read is an error only for a rule that needs it.

If your program already has the message, it needs no bytes and no block:

```smalltalk
line := CELRecord type: 'shop.Order.Line' fields: { 'name' -> 'tea' }.
rule valueWith: { 'box' -> (CELAny holding: line named: 'shop.Order.Line') }. "true"
```

## Extensions

An extension is a field that somebody else adds to a message of proto2. Its name is the full one.

```smalltalk
gifts := CELProtobufSchema new.
gifts
	extension: 'gift.note' type: 'string' of: 'shop.Order';
	extension: 'gift.price' type: 'int64' of: 'shop.Order' default: 5;
	repeatedExtension: 'gift.colors' type: 'string' of: 'shop.Order'.
environment schema: gifts.
(environment compile: 'proto.hasExt(order, gift.price) || proto.getExt(order, gift.price) == 5') valueWith: empty. "true"
```

A rule can also write ``order.`gift.price` ``.

## Two editions of one message

The types belong to the environment. So make one environment for each edition. Neither knows the messages of the other one, and a rule of one edition cannot read a field that only the other one has.

```smalltalk
first := CELEnvironment extended.
first
	schema: CELOrderExample firstEdition;
	variable: 'order' type: 'shop.Order'.
second := CELEnvironment extended.
second
	schema: CELOrderExample secondEdition;
	variable: 'order' type: 'shop.Order'.
(second compile: 'order.note == ""') valueWith: { 'order' -> CELOrderExample new }. "true"
first compile: 'order.note == ""'. "CELTypeError: Line 1, column 6: The type ""shop.Order"" has no field ""note"""
```

## When something is wrong

| What | Kind of the error |
| --- | --- |
| The rule names a type or a field that is not there | the type checker refuses the rule |
| The same behind `dyn` | `noSuchField` |
| A message has a value of another type than the field | `typeMismatch` |
| A number does not fit into the field | `overflow` |
| A message has two fields of one `oneof` | `invalidArgument` |
| The type in an `Any` is not known, or nobody can read it | `unknownType` |
| Your accessor or your block fails | `functionError` |

The error has the position in the rule. [An explanation](explanations.md) shows the fields that are set, marks a default with `(not set)`, and writes the name of an enumeration beside its number.

## Messages that are values

Some messages of `google.protobuf` are only another form of a value. They need no schema. A rule can write them, and gets the value:

| Message of `google.protobuf` | Value |
| --- | --- |
| `BoolValue`, `Int32Value`, `Int64Value`, `UInt32Value`, `UInt64Value`, `FloatValue`, `DoubleValue`, `StringValue`, `BytesValue` | the value inside |
| `Timestamp`, `Duration` | a timestamp, a duration |
| `Struct`, `ListValue`, `Value` | the map, the list or the value of JSON |

```smalltalk
CEL evaluate: 'google.protobuf.Int64Value{value: 3} + 4'. "7"
CEL evaluate: 'google.protobuf.Struct{fields: {"a": 1}}.a'. "1.0"
CEL evaluate: 'google.protobuf.Duration{seconds: 60} == duration("1m")'. "true"
```

Your program gives the value itself: an `Integer`, a `DateAndTime`, a `Dictionary`. This is also so for a field of these types. For a variable that can be `null`, declare a type such as `int_wrapper`.

## From declared accessors to a schema

Without a schema, a program can [declare the fields](objects.md) of a class of messages, as for any other class. This still works. A rule then sees an object, not a message: it cannot write one, `==` asks whether two objects are the same one, and a field that is `nil` is an error.

Before:

```
environment := CELEnvironment new
	declare: ShopLine as: 'Line' with: [ :type |
		type field: 'name' type: 'string' do: [ :line | line name ifNil: [ '' ] ] ];
	declare: ShopOrder as: 'Order' with: [ :type |
		type
			field: 'unit_count' type: 'int' selector: #unitCount;
			field: 'lines' type: 'list<Line>' selector: #lineList ];
	variable: 'order' type: ShopOrder;
	yourself
```

After:

```
schema := CELProtobufSchema new.
schema message: 'shop.Line' do: [ :line |
	line
		class: ShopLine;
		field: 'name' type: 'string' ].
schema message: 'shop.Order' do: [ :order |
	order
		class: ShopOrder;
		field: 'unit_count' type: 'int32'.
	(order repeated: 'lines' type: 'shop.Line') reader: #lineList; writer: #lineList: ].
environment := CELEnvironment new
	schema: schema;
	container: 'shop';
	variable: 'order' type: 'shop.Order';
	yourself
```

- Use the types of Protobuf, such as `int32`, and not those of CEL. A number that does not fit is then an error.
- Leave out the blocks that make a zero from `nil`.
- Leave out the selectors that are the name of the field in the style of Smalltalk.
- Give the variable the name of the message, and not the class.
- Rules that ask `has(order.unit_count)` change: with `field:type:` a zero is not set. Use `optional:type:` if the message knows the difference.
- Rules that compare two messages with `==` now compare their fields.

## What is not here

This library does not read `.proto` files, read or write bytes, or generate classes. This is the work of a Protobuf library.
