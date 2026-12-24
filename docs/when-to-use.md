# When to use it

Use CEL when **the user of a program decides something**, and the program must stay safe:

- who can edit a document
- which orders need a second look
- whether a document of JSON is correct
- which events send a message

The user writes a condition, or a small calculation. The program evaluates it on one object, or on many objects one after the other.

## When something else is better

| You want to | Use |
| --- | --- |
| find or change values in a document of JSON | [pharo-jsonpath](https://github.com/Gabriel-Darbord/pharo-jsonpath) |
| find what follows from many facts, again and again: who depends on whom, what can be reached | [pharo-datalog](https://github.com/Gabriel-Darbord/pharo-datalog) |
| run rules that your own team writes, and that are released with the program | a block or a method of Pharo |
| do something when a rule is true | your own code, after the rule |
| write a program with functions, loops and state | a programming language |

**JSONPath** answers *where*. `$.orders[?@.total > 100]` gives the orders and their places in the document. A rule in CEL answers *whether*, or gives a value that it calculated. JSONPath has no arithmetic, no types and no functions of yours. A rule can use the results of a path: give them to it as a variable.

**Datalog** answers *what follows*. Its rules call each other, and it finds everything that is true. A rule in CEL sees only the values that it was given, cannot call another rule, and cannot call itself. For "is this user in the group, or in a group of the group", use Datalog, or add a [function](functions.md) that knows it.

**A block** has everything, and so it can do everything: delete files, or never end. Do not make one from the text of a stranger.
