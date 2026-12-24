# Write rules

A rule in CEL is one expression. It has no variables to assign, no loops, and no statements. It reads values that the program gives to it, and it has one value itself.

```
user.age >= 18 && "editor" in user.roles
```

`user` is a variable. The program says which variables there are. `user.age` reads a field. The value of the whole rule is `true` or `false`.

The examples on this page can run in a playground. The text after an example is its result, as Pharo prints it.

## Values

| Type | Written as |
| --- | --- |
| `bool` | `true`, `false` |
| `int` | `42`, `-7`, `0x2A`: an integer of 64 bits |
| `uint` | `42u`: an integer of 64 bits that is never negative |
| `double` | `1.5`, `1e3`: a number with a decimal point |
| `string` | `"text"` or `'text'` |
| `bytes` | `b"text"`, `b"\xff"` |
| `null_type` | `null` |
| `list` | `[1, 2, 3]` |
| `map` | `{"name": "Ada", "age": 36}` |
| `timestamp` | `timestamp("2026-01-31T12:00:00Z")` |
| `duration` | `duration("1h30m")` |

A string can have the escapes `\n`, `\t`, `\"`, `\\`, `\x41` and `\u00e9`. After an `r`, as in `r"\d+"`, a backslash is only a backslash. This is useful for regular expressions. A string between `"""` can have several lines.

`//` starts a comment.

Some words cannot be the name of a variable, because CEL keeps them for later: `as`, `break`, `const`, `continue`, `else`, `for`, `function`, `if`, `import`, `let`, `loop`, `package`, `namespace`, `return`, `var`, `void` and `while`. They can be the name of a field.

## Operators

From the ones that are applied first to the ones that are applied last:

| Operator | What it does |
| --- | --- |
| `a.b`, `a[b]`, `f(a)` | read a field, an element or a key; call a function |
| `!a`, `-a` | not, minus |
| `a * b`, `a / b`, `a % b` | multiply, divide, remainder |
| `a + b`, `a - b` | add, subtract; `+` also joins strings, bytes and lists |
| `==`, `!=`, `<`, `<=`, `>`, `>=`, `in` | compare; `in` looks for an element of a list, or a key of a map |
| `a && b` | and |
| `a \|\| b` | or |
| `c ? a : b` | `a` if `c` is true, else `b` |

Some rules may surprise you:

- **Numbers of different types do not mix.** `1 + 1.0` is an error. Write `double(1) + 1.0`. But they can be compared: `1 == 1.0` and `1 < 1.5` are true.
- **Dividing integers gives an integer.** `7 / 2` is `3`.
- **A number never wraps around.** If the result has more than 64 bits, it is an error.
- **Positions start at 0.** The first element of a list is `list[0]`.

```smalltalk
CEL evaluate: '7 / 2'. "3"
CEL evaluate: '1 == 1.0'. "true"
CEL evaluate: '1 + 1.0'. "CELEvaluationError: ""+"" cannot be applied to (int, double)"
CEL evaluate: '9223372036854775807 + 1' "CELEvaluationError: The result does not fit in the type ""int"""
```

## Lists and maps

These macros look at each element. `x` is a name that you choose.

| Macro | What it gives |
| --- | --- |
| `list.all(x, x > 0)` | whether it is true for all elements |
| `list.exists(x, x > 0)` | whether it is true for at least one |
| `list.exists_one(x, x > 0)` | whether it is true for exactly one |
| `list.filter(x, x > 0)` | the elements for which it is true |
| `list.map(x, x * 2)` | a list of the new values |
| `list.map(x, x > 0, x * 2)` | the new values, only of the elements for which it is true |

On a map, `x` is a key. With two names, you get the position and the element of a list, or the key and the value of a map.

```smalltalk
CEL evaluate: '[3, -1, 2].filter(x, x > 0).map(x, x * 10)'. "#(30 20)"
CEL evaluate: '{"ada": 36, "bob": 12}.exists(name, name == "bob")'. "true"
CEL evaluate: '{"ada": 36, "bob": 12}.all(name, age, age >= 18)'. "false"
CEL evaluate: 'size([1, 2, 3]) == 3 && 2 in [1, 2, 3]' "true"
```

## What is missing

Reading a key that a map does not have is an error. `has(a.b)` says whether it is there. `a.?b` gives an *optional* value: one that can be missing. `orValue` says what to take then.

```smalltalk
user := STONJSON fromString: '{"name": "Ada"}'.
CEL evaluate: 'user.nickname' with: { 'user' -> user }. "CELEvaluationError: There is no such key in the map"
CEL evaluate: 'has(user.nickname)' with: { 'user' -> user }. "false"
CEL evaluate: 'has(user.nickname) ? user.nickname : user.name' with: { 'user' -> user }. "'Ada'"
CEL evaluate: 'user.?nickname.orValue(user.name)' with: { 'user' -> user } "'Ada'"
```

`a.?b.?c` goes on through what is missing. `[?a, ?b]` and `{?"key": a}` leave out what is missing.

## Errors, `&&` and `||`

An error in one part of a rule does not always make the rule fail. `&&` and `||` do not depend on the order of their operands:

- `false && error` is `false`, and `error && false` is `false` too.
- `true || error` is `true`, and `error || true` is `true` too.

If the other operand does not decide the result, the error stays. `all` and `exists` do the same for their elements. This is different from most languages. It means that you cannot protect a part only with its position. The condition before it must decide the result, and it does here:

```smalltalk
CEL evaluate: 'x != 0 && 10 / x > 1' with: { 'x' -> 0 }. "false"
CEL evaluate: '10 / x > 1 && x != 0' with: { 'x' -> 0 }. "false"
CEL evaluate: '10 / x > 1 && x == 0' with: { 'x' -> 0 } "CELEvaluationError: Division by zero"
```

`c ? a : b` evaluates only the part that it needs.

## Strings

`size`, `contains`, `startsWith`, `endsWith` and `matches` are in every implementation of CEL. `matches` looks for a [regular expression](regular-expressions.md) anywhere in the string. Start it with `^` and end it with `$` for the whole string.

`CELEnvironment extended` has more functions: `charAt`, `indexOf`, `lastIndexOf`, `substring`, `replace`, `split`, `join`, `trim`, `reverse`, `lowerAscii`, `upperAscii`, `format`.

```smalltalk
CEL evaluate: '"ada@example.org".matches("^[a-z]+@[a-z.]+$")'. "true"
CEL evaluate: '" Ada ".trim().lowerAscii() + "!"'. "'ada!'"
CEL evaluate: '"a,b,c".split(",").size()'. "3"
CEL evaluate: '"%s is %d years old".format(["Ada", 36])' "'Ada is 36 years old'"
```

## Time

A timestamp is a point in time. A duration is a length of time, such as `duration("90s")` or `duration("1h30m")`. The longest unit is the hour: a day is `24h`.

```smalltalk
CEL evaluate: 'timestamp("2026-01-31T12:00:00Z") - timestamp("2026-01-30T12:00:00Z") == duration("24h")'. "true"
CEL evaluate: 'timestamp("2026-01-31T23:30:00Z").getHours("Europe/Paris")'. "0"
CEL evaluate: 'timestamp("2026-01-31T12:00:00Z").getMonth()' "0"
```

`getFullYear`, `getMonth`, `getDate`, `getDayOfWeek`, `getHours`, `getMinutes`, `getSeconds` and others read one part of a timestamp. They answer in UTC if no time zone is given. The first month is 0, the first day of the week is Sunday, and it is 0. `getDate` counts from 1, and `getDayOfMonth` from 0. A rule has no function for the current time: the program gives it as a variable.

## Types

`int("42")`, `string(3)`, `double(1)`, `bool("true")` and the others change a value into another type. If this is not possible, it is an error. `type(x)` gives the type of a value: `type(1) == int`.

The program compiles a rule before it runs. It then finds most mistakes: a name that does not exist, or a string where a number is needed. A value of the type `dyn` can be anything. It is checked only when the rule runs. The values in JSON have this type.

## More functions

`CELEnvironment extended`, and `CEL evaluate:`, also have these functions. An environment made with `new` has them only if the program adds them. [Add functions](functions.md) lists the libraries.

```smalltalk
CEL evaluate: 'math.greatest(3, 8, 5)'. "8"
CEL evaluate: '[3, 1, 2].sort()'. "#(1 2 3)"
CEL evaluate: 'sets.contains([1, 2, 3], [2, 3])'. "true"
CEL evaluate: 'cel.bind(n, size("hello"), n * n)'. "25"
CEL evaluate: 'base64.encode(b"hello")'. "'aGVsbG8='"
CEL evaluate: 'ip("192.168.0.1").family()' "4"
```

The [specification](https://github.com/cel-expr/cel-spec/blob/v0.27.0/doc/langdef.md) has the whole language.
