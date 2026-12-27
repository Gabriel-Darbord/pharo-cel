# The official conformance suite

These files are the tests of [cel-expr/cel-conformance](https://github.com/cel-expr/cel-conformance) at commit `20cde099473f1556c341b0e82068d23bcd4618e9` (21 December 2026). They keep their licence, the Apache License 2.0, in [`LICENSE`](LICENSE).

The project publishes them in the text form of Protobuf. Here they are JSON, in the mapping that Protobuf defines, with the names of the fields unchanged. A program in Go converts them once. In `type_signatures.json` each environment is a text in YAML; the program adds the same content as JSON, in the fields `env` and `exported_env`. Nothing else is changed.

To make them again, clone the suite at that commit, and the [specification](https://github.com/cel-expr/cel-spec) at `v0.27.0`. Then run this in `tools/`:

```bash
go run ./suite-json <cel-conformance> <cel-spec> ../conformance
```

`CELConformanceTest` and `CELTypeSignaturesTest`, in the package `CEL-Tests`, run them. [`docs/conformance.md`](../docs/conformance.md) says what is compared, and which one is left out.

## The messages of the suite

[`schemas/test_all_types.json`](schemas/test_all_types.json) holds the messages and enumerations that the suite defines in its `.proto` files, at the same commit: names, types, labels, presence and defaults. So the tests need no reader of `.proto` files. The field `packed` has each `google.protobuf.Any` that a test writes as bytes, with what is in it. So they need no reader of bytes either.

To make it again, run this in `tools/`:

```bash
go run ./schema-json -packed ../conformance <cel-conformance>/proto ../conformance/schemas/test_all_types.json \
  cel/expr/conformance/proto2/test_all_types.proto \
  cel/expr/conformance/proto2/test_all_types_extensions.proto \
  cel/expr/conformance/proto3/test_all_types.proto
```

It holds no answers. The expected values stay in the files of the suite, which nobody changed.

## The messages of the shop

[`schemas/shop.json`](schemas/shop.json) has the same form. It holds the messages of [`tools/shop`](../tools/shop), which are no part of the suite. The [comparison with cel-go](cel-go/README.md) uses them to see that nothing works only for the messages of the suite. To make the file and the Go code of the messages again, run this in `tools/`:

```bash
go run ./proto-go . shop/legacy/legacy.proto shop/shop.proto
go run ./schema-json . ../conformance/schemas/shop.json shop/legacy/legacy.proto shop/shop.proto
```
