# Rules of strangers

A rule that somebody else wrote runs inside your image. This page says what stops it from doing harm, and what is left for you to do.

## It reaches nothing else

A rule can use the variables, the functions and the types of its environment. It cannot name a class of the image, and an object answers only what its class declares: see [Give your objects to a rule](objects.md). An error message says nothing about an object, except the name that was given to its type.

## It stops

Everything that a rule does has a cost. Reading a variable or a field costs about 1, and so does a call of a simple function. Going through a text costs 1 for 10 characters. A loop pays for each element, and more if thousands of numbers or operators are repeated in it. An operation on a long list pays for its length. The cost is taken *before* the work is done, so a rule cannot even begin something that is too large.

When the cost is more than the limit, the rule stops. No operator of the rule can hide this.

```smalltalk
expensive := 'lists.range(1000).all(a, lists.range(1000).all(b, lists.range(1000).all(c, true)))'.
rule := CELEnvironment extended compile: expensive.
rule valueWith: {  }. "CELLimitExceeded: The rule costs more than 1000000"
```

The limit is for one evaluation. It is 1,000,000 if you say nothing, which is what Kubernetes allows for one rule. Most rules need less than 1,000, so a lower limit is a good idea:

```smalltalk
small := CELEnvironment new
	limit: 1000;
	variable: 'roles' type: 'list<string>';
	compile: 'roles.exists(r, r == "editor")'.
(small evaluateWith: { 'roles' -> #( 'author' 'editor' ) }) cost. "7"
```

## Refuse it before it runs

The cost can also be estimated. The answer is a range. How long a text or a list of your program can be is not known, so say it. Else the largest cost can be infinite.

```smalltalk
environment := CELEnvironment new
	variable: 'roles' type: 'list<string>';
	sizeOf: 'roles' atMost: 100;
	sizeOf: 'roles.@items' atMost: 20;
	yourself.
(environment compile: 'roles.exists(r, r == "editor")') estimatedCost largest. "361.0"
```

`user.roles` is the path of a field, `@items` stands for the elements of a list, and `@keys` and `@values` for what is in a map.

`estimateLimit:` refuses a rule when it is compiled, so that its author sees it at once:

```smalltalk
environment
	estimateLimit: 1000;
	compile: 'roles.all(a, roles.all(b, a == b))'. "CELCostError: The rule can cost 60201, and the limit is 1000"
```

The estimate does not replace the limit. In three cases a rule can cost more than its largest estimate. The first is a search for *all* matches of a pattern such as `a(.*b)?`. The second is a value of your program that a rule converts each time that it reads it, where the type says only `dyn` or `google.protobuf.Any`: a set, a `CELAny`, or a list in a message. Declare a more exact type to have it counted, such as `list<google.protobuf.Any>` or the type of the message. The third is a map whose keys were chosen to have the same hash in Pharo: it is slow to make a dictionary of it, for the result or for a function of your program. And your values can be longer than you said. The limit counts all of this while the rule runs.

## Other limits

| What | Limit |
| --- | --- |
| Length of the text of a rule | 100,000 characters |
| Depth of an expression | 250 levels |
| Elements of `lists.range` | 1,000,000 |
| Digits after the point in `format` | 100 |
| Size of a regular expression | 10,000 instructions |
| Repetitions in a regular expression, as in `a{1000}` | 1,000 |

[Regular expressions](regular-expressions.md) run in a time that grows with the length of the text only. No pattern makes them slow.

## What was measured

`CELLimitTest>>expensiveRules` has rules that were written to take as much time or memory as possible. They ran in Pharo 14 on a laptop with an Apple processor, with the limit of 1,000,000. The memory is all that was allocated from the start to the end. Nearly all of it was free again at once: the memory that stays did not grow.

| Rule | Result | Time | Memory allocated |
| --- | --- | --- | --- |
| Four loops of 1,000 in each other | stopped | 16 ms | 4 MB |
| A text that doubles 60 times | stopped | 20 ms | 11 MB |
| A list that has itself twice inside, 60 times | stopped | 52 ms | 133 MB |
| A map that has itself twice inside, compared | stopped | 272 ms | 904 MB |
| A text that doubles with `regex.replace` | stopped | 386 ms | 1,334 MB |
| 100,000 different regular expressions | stopped | 326 ms | 553 MB |
| `(a+)+` on 65,536 characters | gives its value | 5 ms | 1 MB |
| `a{1000}` repeated 1,000 times, 4 times over | refused | 1 ms | 0 MB |
| Large maps whose keys have the same hash | stopped | 9 ms | 18 MB |
| A loop over a list of 40,000 numbers in the text | stopped | 295 ms | 476 MB |
| A pattern that is found at each character of a text | stopped | 2.8 s | 4,408 MB |
| Different patterns with 300 stars | stopped | 1.3 s | 939 MB |
| A set of 1,024 letters, repeated 900 times | stopped | 1.0 s | 1,946 MB |
| `\B` repeated 900 times | stopped | 930 ms | 3,550 MB |
| A time zone with a long name | stopped | 700 ms | 303 MB |
| A time zone that does not exist | stopped | 140 ms | 161 MB |
| Doubles with very many digits | stopped | 505 ms | 754 MB |
| 10,000 brackets in each other | refused | 0 ms | 0 MB |
| A text of 1,000,000 characters | refused | 0 ms | 0 MB |

The other rules in the list take less. The slowest operations that were found are those of regular expressions. They take less than 4 microseconds for a cost of 1, also in some ten thousand rules with patterns made by chance. So a rule stops within about 4 seconds in the worst case. With a limit of 10,000 this is 40 milliseconds. A busy computer takes longer.

One thing is not counted: the names of the time zones are read from the disk once, when a rule needs one for the first time. This takes some milliseconds. After that, a name that does not exist is no reason to look at the disk again.

To compile a rule has no cost, but the text has a largest length, and the time grows with it. `CELLimitTest>>largeRules` has texts of nearly 100,000 characters that were written to be slow: 40,000 values in a `cel.block`, names with hundreds of parts, thousands of large regular expressions, or hundreds of groups in each other. The slowest text that was found took less than 1 second to compile. The estimate, which `estimateLimit:` needs too, took less than 1 second more.

## What is left for you

- **Choose the limit** for the number of rules and the number of objects that you have. The limit is for one evaluation, not for all of them.
- **Give a cost to your functions** and methods when they are slow. A block that never ends is not stopped.
- **Declare only what reads.**
- **Limit the size of what you give**, if it comes from a stranger too.
- **Show the errors of a rule** to its author, but look at `cause` yourself: it can have data of your program.
- **Do not put the result in a query or a page without care.** A text that a rule gives is a text of a stranger.
