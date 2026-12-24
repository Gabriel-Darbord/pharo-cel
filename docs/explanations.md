# See why

## Why a rule gave its result

`explainWith:` evaluates a rule and keeps what decided the result.

```smalltalk
rule := CELEnvironment new
	variable: 'age' type: 'int';
	variable: 'roles' type: 'list<string>';
	compile: 'age >= 18 && roles.exists(r, r == "editor")'.
explanation := rule explainWith: { 'age' -> 20. 'roles' -> #( 'reader' ) }.
explanation value. "false"
explanation part parts size. "1"
```

`explanation text` writes it:

```
age >= 18 && roles.exists(r, r == "editor"): false
  roles.exists(r, r == "editor"): false
    roles: ["reader"]
    r == "editor": false
      r: "reader"
```

`age >= 18` is not there, because it was true: it is not the reason. Of an `all` that is false, only the elements that failed are there.

- Each `CELPart` has the text of a part of the rule, its value and its own parts. A program can show them in its own way.
- Of a long loop, an explanation shows the first parts and the last one, and says how many it left out.
- The values of your program are in the explanation. Show it only to people who can see them.
- It takes longer than `valueWith:`. Use it for the one evaluation that somebody asks about.

## In the inspector

- **A rule** has the pane *Tree*: its parts, with the type and the estimated cost of each.
- **An explanation** has the panes *Why* and *Text*.
- **An environment** has the panes *Names* and *Functions*: what a rule can use.

The group `Core` of the baseline does not load them.

## What an evaluation costs

```smalltalk
(rule evaluateWith: { 'age' -> 20. 'roles' -> #( 'reader' ) }) cost. "6"
rule estimatedCost isLimited. "false"
```

## Write a rule again

A rule keeps its tree. The tree can be printed as an expression with the same meaning, and it can be visited with a `CELNodeVisitor`.

```smalltalk
rule node printString. "'age >= 18 && roles.exists(r, r == ""editor"")'"
(CELEnvironment new parse: '(1+2)  *3') printString. "'(1 + 2) * 3'"
```
