# Speed

Each rule was compiled once and evaluated for 100,000 objects. The table has the time for all of them, the best of five runs. This was in Pharo 14 on a laptop with an Apple processor that also did other work, so take the numbers as an order of size.

| Rule | This library, objects | This library, dictionaries | Block of Pharo | cel-go, objects | cel-go, objects, with the cost |
| --- | --- | --- | --- | --- | --- |
| `user.age >= 18` | 57 ms | 68 ms | < 1 ms | 10 ms | 19 ms |
| `user.age >= 18 && user.roles.exists(r, r == "editor")` | 102 ms | 114 ms | 6 ms | 23 ms | 44 ms |
| `user.age * 2 + 1 > 30 \|\| user.nickname.startsWith("x")` | 102 ms | 107 ms | 2 ms | 13 ms | 28 ms |
| `user.name.matches("^P[0-9]+ .*$")` | 184 ms | 164 ms | – | 25 ms | 38 ms |
| `user.age > 3 ? user.roles.map(r, r + "!").size() > 1 : false` | 154 ms | 167 ms | 15 ms | 44 ms | 73 ms |

- One evaluation takes about one or two microseconds.
- This library always counts the cost. The fair comparison is with the last column: cel-go is about 2 to 5 times faster.
- A block is 10 times faster and more. If you write the rule yourself, use a block.
- Compiling the second rule takes about 60 microseconds, so compile it once and keep it.

## How a rule runs

A compiled rule is a tree of small objects, the `CELStep`s. Each one gives the value of one part. The profiler showed that the time goes into the operations on the values, and not into the tree. So a rule is not turned into bytecode.

## For many objects

- Keep the `CELRule`. Making `CELEnvironment extended` takes longer than compiling a rule.
- Use one dictionary for all evaluations, and change only what is different.
- Use `resultWith:` instead of `valueWith:` when many rules fail. Signaling an error is slow.
- Declare the types. A checked rule knows more, and a `dyn` is looked at each time.

## Measure it again

```
CELBenchmark new report
```

`CELBenchmark` is in the package `CEL-Tests`. For cel-go, run this in `tools/`:

```bash
go run ./benchmark
```
