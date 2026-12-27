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

## Messages of Protobuf

The same rules and people, but `user` is now a [message](protobuf.md). The first column is the path above, a class that is declared. The second one has the same objects, whose class stands for a message. The third one has `CELRecord`s. Each cell is the time for 100,000 evaluations, and the memory that one evaluation allocates.

| Rule | Declared objects | Objects as messages | Records |
| --- | --- | --- | --- |
| `user.age >= 18` | 53 ms, 1.6 kB | 61 ms, 1.6 kB | 98 ms, 2.3 kB |
| `user.age >= 18 && user.roles.exists(r, r == "editor")` | 80 ms, 1.7 kB | 104 ms, 2.3 kB | 142 ms, 2.9 kB |
| `user.age * 2 + 1 > 30 \|\| user.nickname.startsWith("x")` | 79 ms, 1.6 kB | 93 ms, 1.8 kB | 143 ms, 2.9 kB |
| `user.name.matches("^P[0-9]+ .*$")` | 117 ms, 3.5 kB | 133 ms, 3.7 kB | 166 ms, 4.3 kB |
| `user.age > 3 ? user.roles.map(r, r + "!").size() > 1 : false` | 115 ms, 1.9 kB | 146 ms, 2.7 kB | 202 ms, 3.3 kB |
| `has(user.nickname) && user.age != 0` | – | 105 ms, 2.6 kB | 152 ms, 3.2 kB |
| `shop.Person{name: user.name, age: user.age + 1}` | – | 302 ms, 7.6 kB | 343 ms, 6.9 kB |
| `user == shop.Person{…}`, with all four fields | – | 642 ms, 13.4 kB | 743 ms, 13.7 kB |

- An object as a message takes about a third more time at most than a declared object, because each value is compared with the type of its field.
- A record takes about half a microsecond more, because the names of its fields are checked first. With more fields it takes longer.
- The memory is mostly garbage of the evaluation. Nothing stays after it.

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
