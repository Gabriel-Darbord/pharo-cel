# Tests and differences

This page says how the library is checked, and where it differs from other implementations of CEL.

## The official suite

The suite is [cel-expr/cel-conformance](https://github.com/cel-expr/cel-conformance) at commit `20cde09`, for version 0.27.0 of the [specification](https://github.com/cel-expr/cel-spec). It is stored in [`conformance`](../conformance/README.md) as JSON.

All its 2,923 tests of expressions run, and all of them pass. The type, the value and the error of each one are compared. No test is left out, and no test has another answer here than in the suite.

| File | Tests | File | Tests | File | Tests |
| --- | --- | --- | --- | --- | --- |
| `basic` | 42 | `integer_math` | 64 | `plumbing` | 5 |
| `bindings_ext` | 8 | `lists` | 39 | `proto2` | 118 |
| `block_ext` | 37 | `lists_ext` | 52 | `proto2_ext` | 18 |
| `comparisons` | 524 | `logic` | 30 | `proto3` | 129 |
| `conversions` | 109 | `macros` | 44 | `regex_ext` | 56 |
| `dynamic` | 226 | `macros2` | 46 | `sets_ext` | 112 |
| `encoders_ext` | 4 | `math_ext` | 199 | `string` | 51 |
| `enums` | 39 | `namespace` | 14 | `string_ext` | 216 |
| `fields` | 60 | `network_ext` | 69 | `timestamps` | 94 |
| `fp_math` | 30 | `optionals` | 112 | `type_deduction` | 106 |
| | | `parse` | 219 | `wrappers` | 51 |

`CELConformanceTest>>testManifest` has these numbers too, and fails when a test is missing.

Many tests use messages that the suite defines, such as `TestAllTypes`. A file with their fields is given to a [schema](protobuf.md), as a program would do it. The library knows nothing about these messages.

One more file, `type_signatures`, has 50 environments with the text of each type. 49 run and pass. The other one, `duplicate_type_key`, is about reading a file of YAML with the same key twice. The library does not read an environment from a file, so there is nothing to compare.

## Beside cel-go

[cel-go](https://github.com/cel-expr/cel-go) v0.33.5 and this library got the same 100,000 random expressions with random values, right and wrong ones, in two runs of 50,000. For each expression, the type, and the value or the kind of the error were compared. No rule stopped with an error of the library itself.

About 6% of the expressions gave a difference. Each was judged with the specification and the official suite. `CELComparedCase` sorts them into these kinds:

| Kind | How many, in 100,000 |
| --- | --- |
| Our type says less: `dyn` for a type that nothing decides, or `list<type>` for `[int, uint]` | 2,028 |
| Looking for a key in a value that has none, such as `dyn(1).a`: cel-go says that the key is missing, we say that the operation does not exist | 1,405 |
| A map with the same key twice: an error in the specification, cel-go keeps the last value | 1,042 |
| `cel.bind(a, int, 1)`: cel-go cannot give a name to a type | 707 |
| Keys of a map of a wrong type, such as `{1.5: 1}`: cel-go accepts them, or fails with an internal error | 268 |
| cel-go refuses a rule because it chose a type for `[]`, `{}` or `optional.none()` | 176 |
| One part is unknown and another one fails: cel-go answers the unknown part, we answer the error | 140 |
| `indexOf` from a position after the end: cel-go gives -1, the suite wants an error | 108 |
| The message for `NaN` in `math.greatest` and `math.least` | 82 |
| `dyn("").map(x, x)`: cel-go accepts an empty string as an empty list | 21 |
| A wrong regular expression that is not needed: cel-go does not read it | 19 |
| `NaN < "a"` behind `dyn`: cel-go gives `false`, we say that the operation does not exist | 11 |
| `{?"k": null}`: cel-go does not take `null` for an optional value | 8 |
| `null[0]` and similar parts: cel-go says `dyn` | 7 |
| Other kinds with fewer than 10 cases each | 27 |
| Judged one by one | 15 |

The other kinds: a type of cel-go that says less than ours, a type as a key of a map, `null` or a value in one list, `-duration`, durations of more than 292 years, an index that is no `int`, constants that cel-go reads before the rule runs, and `math.greatest` on a list behind `dyn`.

The 15 cases that were judged one by one:

- cel-go writes and counts durations with a `double`, and so loses the last digits.
- `t.lastIndexOf(t, n)` with the size of the text as its position.
- Two parts of a rule fail, and another one is reported.
- cel-go does not look into an optional value that is held in a map.

Three more things are different, and the random expressions avoid them:

- We accept `2026-01-01t00:00:00z` in small letters, as RFC 3339 does.
- We refuse `double("1_000")`.
- `string(timestamp)` is always in UTC. cel-go keeps the time zone of the text.

### Messages of Protobuf

Another 100,000 random expressions, in ten runs of 10,000, are about messages: those of the suite in proto2 and proto3, and those of a small shop that the suite does not know. For cel-go the messages are made with the Go code that Protobuf generates. Here they are `CELRecord`s. For each expression, the type, the chosen functions, the presence of the fields, and the value or the kind of the error were compared. A message without a required field is compared too. JSON cannot hold a few values, such as an infinite number in a `google.protobuf.Value`. Of these, only the type was compared. No rule stopped with an error of the library itself.

About 5% of the expressions gave a difference. `CELComparedMessageCase` sorts them. These kinds are only about messages:

| Kind | How many, in 100,000 | What the specification says |
| --- | --- | --- |
| Reading an `Any` that is not set: we give an error, cel-go gives `null` | 661 | An `Any` is the message in it, "or error". The suite wants an error for `Any{}`. |
| A message with the same field twice: we refuse it, cel-go keeps the last one | 406 | "It is an error to have duplicate keys or field names." |
| Two fields of one `oneof`: we refuse it, cel-go keeps the last one | 170 | "At most one is set." |
| A message with two errors: the two libraries name another one | 63 | It leaves the choice open. |
| A field of an unknown message, such as `has({0: order}[i].id)` without `i`: we say that it is unknown, cel-go gives a value or an error | 16 | A value that needs an unknown part is unknown. |
| `dyn(order)["id"]`: we say that the operation does not exist, cel-go reads the field | 8 | An index is for lists and maps. |
| An `Any` in a list without the name of a type: we give an error for the list, cel-go only for the element | 3 | It leaves the time open. |
| A map in a field of the type `DoubleValue` or `StringValue`: we give an error, cel-go takes the map for the fields of the wrapper | 2 | The value has the wrong type. |
| `null` in a list or a map of `NullValue`: cel-go fails with an internal error | 2 | `null` is the value of `NullValue`. |
| `string(null)`: for cel-go, `null` can also be the address of a network | 1 | It says nothing. No function takes it when the rule runs. |
| `null.?id` behind a condition: we give an error, cel-go an empty optional value | 1 | Selecting a field of `null` is an error. |

The rest are kinds of the first table: a key in a value that has none (1,783), equal keys (785), a name for a type (383), a type that says less (110), a type chosen for `[]`, `{}` or `optional.none()` (92), types of keys (74), `null` for an optional value (43), a part that is unknown and one that fails (34), `indexOf` after the end (21), `NaN` (7), and 11 others.

### The samples

A sample of 1,000 expressions of each sort is stored in [`conformance/cel-go`](../conformance/cel-go/README.md), and a test compares the library with them.

## Rules of Kubernetes

41 rules of the public documentation of Kubernetes run on the objects of its examples: 885 answers. All are equal to those of cel-go. For 32 of them the documentation says what the answer must be, and this is the answer. See [`conformance/kubernetes`](../conformance/kubernetes/README.md).

## What the specification leaves open

- An expression can have 250 levels, and a text 100,000 characters.
- `int` of a duration is its number of nanoseconds.
- `getMilliseconds` of a duration is only the part after the seconds, as the suite wants.
- Lists, maps and calls give the first error of their parts, from left to right.

## Run the tests

Load the group `Tests` from a clone of the repository, because the tests read its files:

```
Metacello new
	baseline: 'CEL';
	repository: 'tonel://path/to/pharo-cel/src';
	load: 'Tests'
```

Then run the package `CEL-Tests` in the test runner. The tests also run the examples of the class comments, and those of these pages.

The programs in `tools/` make the files in `conformance/` again, and the table of `CELRegexCaseFolding`. They are written in Go, and only needed for this. To compare 50,000 new expressions with cel-go:

```bash
cd tools
go run ./differential -count 50000 -seed 4 > expected.jsonl
go run ./differential -messages -count 10000 -seed 4 > messages.jsonl
```

Then, in Pharo:

```
CELComparedCase reportOf: 'expected.jsonl' asFileReference.
CELComparedMessageCase reportOf: 'messages.jsonl' asFileReference
```
