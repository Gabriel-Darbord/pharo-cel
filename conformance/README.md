# The official conformance suite

These files are the tests of [cel-expr/cel-conformance](https://github.com/cel-expr/cel-conformance) at commit `20cde099473f1556c341b0e82068d23bcd4618e9` (21 December 2026). They keep their licence, the Apache License 2.0, in [`LICENSE`](LICENSE).

The project publishes them in the text form of Protobuf. Here they are JSON, in the mapping that Protobuf defines, with the names of the fields unchanged. A program in Go converts them once. In `type_signatures.json` each environment is a text in YAML; the program adds the same content as JSON, in the fields `env` and `exported_env`. Nothing else is changed.

To make them again, clone the suite at that commit, and the [specification](https://github.com/cel-expr/cel-spec) at `v0.27.0`. Then run this in `tools/`:

```bash
go run ./suite-json <cel-conformance> <cel-spec> ../conformance
```

`CELConformanceTest` and `CELTypeSignaturesTest`, in the package `CEL-Tests`, run them. [`docs/conformance.md`](../docs/conformance.md) lists the tests that are left out, with the reason.
