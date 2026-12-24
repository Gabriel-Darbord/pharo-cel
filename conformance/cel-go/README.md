# Random expressions with the answers of cel-go

`expressions.jsonl` holds 1,000 random expressions with random values, right and wrong ones, and what [cel-go](https://github.com/cel-expr/cel-go) says about each. The version of cel-go is the one in [`tools/go.mod`](../../tools/go.mod). `CELComparisonTest`, in the package `CEL-Tests`, compares the library with them.

To make the file again, run this in `tools/`:

```bash
go run ./differential -count 1000 -seed 3 > ../conformance/cel-go/expressions.jsonl
```

To compare many more, write another file, and ask for a report in Pharo:

```smalltalk
CELComparedCase reportOf: 'expected.jsonl' asFileReference
```

[`docs/conformance.md`](../../docs/conformance.md) explains the differences.
