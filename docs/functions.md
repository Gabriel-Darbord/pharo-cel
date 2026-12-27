# Add functions

## The libraries

`CELEnvironment new` has the functions of the specification. `library:` adds others, and `CELEnvironment extended` has them all:

| Class | What it adds |
| --- | --- |
| `CELStringsLibrary` | `charAt`, `indexOf`, `split`, `join`, `format` and others |
| `CELMathLibrary` | `math.greatest`, `math.least`, rounding, operations on bits |
| `CELListsLibrary` | `slice`, `flatten`, `sort`, `sortBy`, `distinct`, `reverse`, `lists.range` and others |
| `CELSetsLibrary` | `sets.contains`, `sets.equivalent`, `sets.intersects` |
| `CELEncodersLibrary` | base 64 |
| `CELOptionalLibrary` | `a.?b`, `optional.of`, `orValue`, `optMap` and others |
| `CELComprehensionsLibrary` | macros with two variables, such as `map.all(k, v, k != v)` |
| `CELBindingsLibrary` | `cel.bind(name, value, expression)` |
| `CELRegexLibrary` | `regex.replace`, `regex.extract`, `regex.extractAll` |
| `CELNetworkLibrary` | IP addresses and ranges of them |
| `CELBlockLibrary` | `cel.block`, which tools write |

The comment of each class has an example. Inspect an environment to see all its functions, with their types.

```smalltalk
(CELEnvironment new
	library: CELStringsLibrary;
	compile: '"a-b".split("-")') valueWith: {  }. "#('a' 'b')"
```

cel-go also has functions for JSON and YAML in its library of encoders. They are not here.

## A function that is a block

```smalltalk
environment := CELEnvironment new
	function: 'vat(double) -> double' do: [ :price | price * 0.2 ];
	function: 'string.shout() -> string' do: [ :text | text asUppercase , '!' ];
	variable: 'price' type: 'double';
	yourself.
(environment compile: 'vat(price) > 10.0') valueWith: { 'price' -> 60.0 }. "true"
(environment compile: '"hello".shout()') valueWith: {  }. "'HELLO!'"
environment compile: 'vat("a")'. "CELTypeError: Line 1, column 1: ""vat"" cannot be applied to (string)"
```

- The text is the *signature*: the name, the types of the arguments and the type of the result.
- With a type before the name, as in `string.shout()`, the function is called on a value. The block gets this value first.
- A name can have a namespace: `tax.vat(double) -> double`.
- The block gets objects of Pharo, and answers one. If the answer does not have the type of the signature, the rule has an error.
- The same name can have several signatures. The types of the arguments choose one. `~T` stands for any type: `pick(list<~T>, int) -> ~T`.
- A function should give the same answer for the same arguments, and change nothing.

## What a function costs

A call costs 1 if you say nothing. This is wrong for a function that is slow, or whose work depends on the size of its arguments. Rules of strangers then can take more time than you think.

```smalltalk
environment
	function: 'words(string) -> list<string>'
		cost: [ :sizes | sizes first * 0.1 + 1 ]
		size: [ :sizes | sizes first ]
		do: [ :text | text substrings ].
(environment compile: 'words("to be or not").size()') valueWith: {  }. "4"
```

The first block gets one array, which has the size of each argument, and answers the cost. The second one gets the same array, and answers the largest size of the result. The size of a text is its number of characters, and the size of a list or a map is its number of elements. Use only `+`, `*`, `min:` and `max:` in them, because the sizes are ranges when a cost is [estimated](safety.md).

## A library of functions

For several functions, make a subclass of `CELLibrary`. Each method with the pragma `cel:` is a function. `CELSetsLibrary` is a short example to read.

```
TextLibrary >> shout: aString
	<cel: 'string.shout() -> string' cost: #textCost:>
	^ aString asUppercase , '!'
```

These methods work on the values of CEL, not on objects of Pharo, so they are faster. The comment of `CELLibrary` says what they get and what they answer. After you change a method in the image, or load a new version of this package, make your environments and rules again: they keep the functions that they had.

## Macros

A macro rewrites a part of a rule before its types are checked. `has`, `all` and `map` are macros. The comment of `CELMacro` shows how to write one, and `macro:` adds it to an environment. `removeMacros` takes away the standard ones, for rules that must have no loops.

```smalltalk
CELEnvironment new
	removeMacros;
	compile: '[1, 2].all(x, x > 0)'. "CELTypeError: Line 1, column 7: ""all"" is not declared"
```
