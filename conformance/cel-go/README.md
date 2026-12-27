# Random expressions with the answers of cel-go

Each file holds 1,000 random expressions with random values, right and wrong ones, and what [cel-go](https://github.com/cel-expr/cel-go) says about each. The version of cel-go is the one in [`tools/go.mod`](../../tools/go.mod). `CELComparisonTest`, in the package `CEL-Tests`, compares the library with them.

- `expressions.jsonl` has values without messages.
- `messages.jsonl` is about messages of Protobuf: those of the official suite, and those of a small shop in [`tools/shop`](../../tools/shop). The values are made with the Go code that Protobuf generates.

To make the files again, run this in `tools/`:

```bash
go run ./differential -count 1000 -seed 3 > ../conformance/cel-go/expressions.jsonl
go run ./differential -messages -count 1000 -seed 3 > ../conformance/cel-go/messages.jsonl
```

To compare many more, write other files, and ask for a report in Pharo:

```smalltalk
CELComparedCase reportOf: 'expected.jsonl' asFileReference.
CELComparedMessageCase reportOf: 'messages.jsonl' asFileReference
```

[`docs/conformance.md`](../../docs/conformance.md) explains the differences.
