# Tests and differences

This page says how the library is checked, which tests are left out, and where it differs from other implementations of CEL.

## The official suite

The suite is [cel-expr/cel-conformance](https://github.com/cel-expr/cel-conformance) at commit `20cde09`, for version 0.27.0 of the [specification](https://github.com/cel-expr/cel-spec). It is stored in [`conformance`](../conformance/README.md) as JSON.

Of its 2,923 tests of expressions, 2,299 run, and all of them pass. The other 624 are left out for one reason: they use messages of Protobuf that the suite defines, such as `TestAllTypes`. A rule cannot write such a message here: see [Protobuf](protobuf.md).

| File | Tests left out |
| --- | --- |
| `dynamic` | 154 |
| `proto3` | 126 |
| `proto2` | 106 |
| `comparisons` | 44 |
| `enums` | 39 |
| `type_deduction` | 37 |
| `wrappers` | 36 |
| `parse` | 26 |
| `proto2_ext` | 18 |
| `block_ext` | 12 |
| `sets_ext` | 12 |
| `optionals` | 11 |
| `string_ext` | 3 |

One more file, `type_signatures`, has 50 environments with the text of each type. 44 run and pass. These 6 are left out:

- `message`, `message_in_collections`, `message_with_container`, `unqualified_message_type_with_container` and `type_message` need the messages of the suite. The parts of `optional_type`, `any` and `any_alias` that name such a message are left out too.
- `duplicate_type_key` is about reading a file of YAML with the same key twice. The library does not read an environment from a file.

A test, `CELConformanceTest>>testWhatIsLeftOut`, fails when these numbers are no longer true.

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

A sample of 1,000 expressions is stored in [`conformance/cel-go`](../conformance/cel-go/README.md), and a test compares the library with it.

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
```

Then, in Pharo:

```
CELComparedCase reportOf: 'expected.jsonl' asFileReference
```
