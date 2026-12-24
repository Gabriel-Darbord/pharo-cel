# Validation rules of Kubernetes

Kubernetes validates its objects with rules in CEL. `rules.json` holds rules of its public documentation, and `objects.json` the objects they are about. They come from [kubernetes/website](https://github.com/kubernetes/website) at commit `7420e6bb42351bac86b577b41cf0aa54e28a4e1a` (24 December 2026), by The Kubernetes Authors, under the licence [CC BY 4.0](LICENSE).

What was changed:

- The examples were in YAML, here they are JSON. The pod that a Deployment or a DaemonSet makes is an object of its own.
- Some rules are in the text of a page, without an object. Objects were written for them. They have a name in words, such as `one primary cluster`, where the others have the name of their file.
- One rule in a table lacks its last parenthesis. It was added.

For each rule and each object, `rules.json` has the answer of [cel-go](https://github.com/cel-expr/cel-go), at the version of [`tools/go.mod`](../../tools/go.mod). Where the documentation says what a rule answers, or what it is for, the answer is marked `documented`, and cel-go agrees.

To make the files again, clone the website at that commit, and run this in `tools/`:

```bash
go run ./kubernetes <website> ../conformance/kubernetes
```

`CELKubernetesTest`, in the package `CEL-Tests`, runs them.
