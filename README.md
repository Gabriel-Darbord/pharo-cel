# CEL for Pharo

[![Pharo](https://img.shields.io/badge/Pharo-13--15-%23aac9ff.svg)](https://github.com/pharo-project/pharo)
[![CI](https://github.com/Gabriel-Darbord/pharo-cel/actions/workflows/ci.yml/badge.svg?branch=main&event=push)](https://github.com/Gabriel-Darbord/pharo-cel/actions/workflows/ci.yml?query=branch%3Amain+event%3Apush)

The [Common Expression Language](https://cel.dev) (CEL) is a small language for rules, such as `user.age >= 18 && "editor" in user.roles`. With this library, the users of your program write such rules, and your program evaluates them on its own objects.

A rule is not a program. It can only read what you declare. It cannot change an object, it always ends, and it stops when it costs too much. So you can accept rules from people that you do not know.

Kubernetes, Envoy and Google Cloud use CEL too. This library is written in Pharo only, and needs no other project. It passes the [official tests](docs/conformance.md).

## Example

```smalltalk
rule := CELEnvironment new
	variable: 'user' type: 'map<string, dyn>';
	variable: 'now' type: DateAndTime;
	compile: 'user.age >= 18 && user.roles.exists(r, r == "editor") && now < timestamp("2100-01-01T00:00:00Z")'.

ada := STONJSON fromString: '{"age": 36, "roles": ["editor", "author"]}'.
bob := STONJSON fromString: '{"age": 40, "roles": []}'.

rule type. "bool"
rule valueWith: { 'user' -> ada. 'now' -> DateAndTime now }. "true"
rule valueWith: { 'user' -> bob. 'now' -> DateAndTime now }. "false"
```

The rule can say why it gave `false`:

```smalltalk
(rule explainWith: { 'user' -> bob. 'now' -> DateAndTime now }) part parts first source. "'user.roles.exists(r, r == ""editor"")'"
```

Objects of your classes work the same way. The class says what a rule can read, and nothing else can be reached:

```
Person >> age
	<celField: 'int'>
	^ age
```

## Load it

In Pharo 13 or later:

```smalltalk
Metacello new
	baseline: 'CEL';
	repository: 'github://Gabriel-Darbord/pharo-cel:main/src';
	load
```

This loads the library and its panes for the inspector. `load: 'Core'` leaves out the panes. `load: 'Tests'` adds the tests.

## What it does not cover

- **Reading Protobuf.** A rule reads and writes messages, when your program [says which messages there are](docs/protobuf.md). It is the work of a Protobuf library to read `.proto` files and bytes, and to make classes. [protobuf-smalltalk](https://github.com/jvdsandt/protobuf-smalltalk) gives you message objects. [PharoProtoBuf](https://github.com/NicolasAnquetil/PharoProtoBuf) plans to read schemas, to have classes for messages, and to generate them.
- **Actions.** A rule gives a value. Your program decides what to do with it.
- **Searching.** A rule is about the values that you give to it. To find values in a JSON document, use [pharo-jsonpath](https://github.com/Gabriel-Darbord/pharo-jsonpath). To derive facts from other facts, use [pharo-datalog](https://github.com/Gabriel-Darbord/pharo-datalog). [When to use it](docs/when-to-use.md) compares them.
- **Code of your own team.** A block of Pharo does the same work much faster, if you trust the person who writes it.

## Documentation

- [Write rules](docs/language.md): the language, for somebody who does not know it.
- [Use the library](docs/usage.md): environments, types, values, results and errors.
- [Give your objects to a rule](docs/objects.md): what a class declares.
- [Add functions](docs/functions.md): functions of your own, the libraries, macros.
- [Rules of strangers](docs/safety.md): the limits, the estimated cost, and what was measured.
- [See why](docs/explanations.md): explanations and the inspector.
- [Regular expressions](docs/regular-expressions.md): what a pattern can have.
- [Protobuf](docs/protobuf.md): rules on messages, without a Protobuf library.
- [Speed](docs/speed.md): beside cel-go and a block of Pharo.
- [When to use it](docs/when-to-use.md), and when something else is better.
- [Tests and differences](docs/conformance.md): the official suite, cel-go, Kubernetes, and how to run the tests.
- [Changelog](CHANGELOG.md)

## License

[MIT](LICENSE). The folder [`conformance`](conformance/README.md) holds files from other projects, with their own licences.
