# Protobuf

CEL was made for messages of Protobuf. This library is not a Protobuf library, and needs none.

## What works

Some messages of Protobuf are only another form of a value. A rule can write them, and gets the value:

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

Your program gives the value itself: an `Integer`, a `DateAndTime`, a `Dictionary`. For a value that can be `null`, declare a type such as `int_wrapper`.

## What is left out

- **Messages that somebody defined.** A rule cannot write `my.package.Person{name: "Ada"}`.
- **What is inside of `google.protobuf.Any`.** The name of the type is known. Reading a message in it is an error, because this needs the definition of the message.
- **Enumerations of messages.**

[Tests and differences](conformance.md) has the number of official tests that need this.

## Give a message to a rule

A message of a Protobuf library is an object. So a rule can read it when you [declare its fields](objects.md).

With [protobuf-smalltalk](https://github.com/jvdsandt/protobuf-smalltalk), a message is an instance of a subclass of `PBMessage`, with one accessor for each field. For its class `PBSmalltalkPackageMessage`:

```
environment := CELEnvironment new
	declare: PBSmalltalkClassInfoMessage as: 'ClassInfo' with: [ :type |
		type
			field: 'name' type: 'string';
			field: 'info_size' type: 'uint' selector: #infoSize ];
	declare: PBSmalltalkPackageMessage as: 'PackageInfo' with: [ :type |
		type
			field: 'name' type: 'string';
			field: 'classes' type: 'list<ClassInfo>' selector: #classList ];
	variable: 'info' type: PBSmalltalkPackageMessage;
	yourself.
rule := environment compile: 'info.name == "Kernel" && info.classes.all(c, c.info_size < 100u)'.
rule valueWith: { 'info' -> aMessage }
```

[PharoProtoBuf](https://github.com/NicolasAnquetil/PharoProtoBuf) reads and writes the fields of a message, and has no classes for messages yet. Read the fields into a dictionary or an object of your own, and give this to the rule.

There is one difference with a real message of Protobuf. There, a field that is not set has the value zero of its type. Here, a field that is `nil` is an error, unless the rule asks with `has`. To have the zero, declare the field with a block:

```
type field: 'name' type: 'string' do: [ :message | message name ifNil: [ '' ] ]
```
