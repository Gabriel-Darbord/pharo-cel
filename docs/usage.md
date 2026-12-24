# Use the library

## Try one expression

```smalltalk
CEL evaluate: '1 + 2'. "3"
CEL evaluate: 'price * 1.2 > 100.0' with: { 'price' -> 90.0 }. "true"
```

This compiles the expression each time, and does not check its types. For a real rule, make an environment.

## Make an environment, compile a rule

A `CELEnvironment` says what a rule can use. A `CELRule` is an expression that is ready to run.

```smalltalk
environment := CELEnvironment new
	variable: 'age' type: 'int';
	variable: 'roles' type: 'list<string>';
	yourself.
rule := environment compile: 'age >= 18 && "editor" in roles'.
rule valueWith: { 'age' -> 20. 'roles' -> #( 'editor' ) }. "true"
```

- `CELEnvironment new` has the functions of the specification. `CELEnvironment extended` has all [libraries](functions.md) of this package too.
- Compile a rule once, and keep it. It can run as often as you want, with other values each time. It keeps nothing between two runs, so several processes can use it at the same time.
- `valueWith:` takes a dictionary or an array of associations.
- Do not change an environment after it has compiled a rule. Make another one.

## Check the type of a rule

The types are checked when the rule is compiled. Ask for the type of the rule, and refuse one that does not give what you need.

```smalltalk
rule type. "bool"
(environment compile: 'age + 1') type. "int"
environment compile: 'age + "1"'. "CELTypeError: Line 1, column 5: ""+"" cannot be applied to (int, string)"
environment compile: 'aeg > 3'. "CELTypeError: Line 1, column 1: ""aeg"" is not declared"
environment compile: 'age > '. "CELSyntaxError: Line 1, column 7: Found the end of the text, but expected an expression"
```

All errors of `compile:` are a `CELCompilationError`. They know their `line`, their `column` and their `position`, to show the place to the author of the rule.

`compileUnchecked:` reads the rule without checking types. The same mistakes are then errors when the rule runs.

## Types

| Write | For |
| --- | --- |
| `'int'`, `'uint'`, `'double'`, `'bool'`, `'string'`, `'bytes'` | simple values |
| `'timestamp'`, `'duration'` or `DateAndTime`, `Duration` | time |
| `'list<string>'`, `'map<string, int>'` | collections |
| `'optional_type<int>'` | a value that can be missing |
| `'int_wrapper'`, `'string_wrapper'` and so on | a value that can be `null` |
| `'dyn'` | anything; it is checked when the rule runs |
| `Person` | an object of your class: see [Give your objects to a rule](objects.md) |

For JSON that is already parsed, `map<string, dyn>` is a good type.

## Values that you give and get

| In a rule | In Pharo |
| --- | --- |
| `int` | an `Integer`; one of more than 64 bits is an error |
| `uint` | an `Integer`; for a variable of the type `dyn`, a `CELUnsigned` |
| `double` | a `Float`; a `Fraction` or a `ScaledDecimal` becomes one |
| `string` | a `String` or a `Symbol`; you get a `String` |
| `bytes` | a `ByteArray` |
| `null` | `nil` |
| `list` | any collection; you get an `Array` or another collection with an order |
| `map` | a dictionary |
| `timestamp`, `duration` | a `DateAndTime`, a `Duration` |
| an optional value | a `CELOptional` |
| a type | a `CELType` |

Giving a value to a rule does not copy it. Only a collection without an order, such as a `Set`, becomes a list first. A rule never changes what you give to it.

A text or bytes that stand in the rule itself are read-only when you get them, because each evaluation gives the same object. Take a `copy` to change one.

## Errors when a rule runs

`valueWith:` signals an error. `resultWith:` answers it, which is better for many evaluations.

```smalltalk
half := CELEnvironment new
	variable: 'x' type: 'int';
	compile: '10 / x'.
half valueWith: { 'x' -> 0 }. "CELEvaluationError: Division by zero"
(half resultWith: { 'x' -> 0 }) isCELValue. "false"
(half resultWith: { 'x' -> 0 }) kind. "#divisionByZero"
(half resultWith: { 'x' -> 0 }) position. "4"
half valueWith: {  }. "CELEvaluationError: The variable ""x"" has no value"
```

If one of your methods or blocks fails while a rule runs, the rule has an error of the kind `#functionError`. Its text does not say what went wrong, because the author of the rule may not know this. Your program finds the error in `cause`.

A rule that costs too much signals `CELLimitExceeded`: see [Rules of strangers](safety.md).

## Values that are not known yet

Sometimes a rule can answer before you know everything. Give a `CELUnknown` for what you do not know. The result is a value, or a `CELUnknown` that names what is missing.

```smalltalk
rule resultWith: { 'age' -> 12. 'roles' -> (CELUnknown named: 'roles') }. "false"
rule resultWith: { 'age' -> 20. 'roles' -> (CELUnknown named: 'roles') }. "a CELUnknown(roles)"
```

This saves a request to a database when the age alone decides.

## Constants and containers

```smalltalk
CELEnvironment new
	constant: 'limits.adult' type: 'int' value: 18;
	container: 'limits';
	variable: 'age' type: 'int';
	compile: 'age >= adult'. "a CELRule(age >= adult)"
```

A constant has the same value in all rules. A container is a prefix that a rule can leave out: with the container `limits`, the name `adult` means `limits.adult` if this exists.

## Time zones

The functions of time read the time zones from the files of the system, in `/usr/share/zoneinfo`. Windows does not have them. There, copy such a folder to the machine, and name it with `CELTimeZone folders:`. Without it, only `UTC` and differences such as `+02:00` work.

The names are read once, when the first rule needs one. They are read again after the image was closed and opened, and after `CELTimeZone folders:`. Capital and small letters are different on each system: `Europe/Paris` is a time zone, and `europe/paris` is none.
