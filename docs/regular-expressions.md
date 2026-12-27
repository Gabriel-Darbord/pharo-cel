# Regular expressions

`matches`, `regex.extract`, `regex.extractAll` and `regex.replace` take a regular expression. CEL wants the syntax of [RE2](https://github.com/google/re2/wiki/Syntax), and the time that RE2 needs: it grows with the length of the text, and never explodes.

```smalltalk
CEL evaluate: '"order-1234".matches(r"^order-\d+$")'. "true"
CEL evaluate: 'regex.extract("id:42", r"id:(\d+)").orValue("none")'. "'42'"
CEL evaluate: 'regex.replace("Ada Lovelace", r"(\w+) (\w+)", r"\2, \1")'. "'Lovelace, Ada'"
```

Write a pattern after an `r`, as in `r"\d"`. Without it, each backslash is written twice.

## What a pattern can have

- Characters, `.`, sets such as `[a-z]`, `[^0-9]` and `[[:alpha:]]`
- `\d`, `\w`, `\s`, `\b` and their opposites, for the characters of ASCII
- `\p{L}`, `\p{Lu}` and the other categories of Unicode
- `*`, `+`, `?`, `{2,5}`, and the lazy forms such as `*?`
- `a|b`, groups `(a)`, `(?:a)` and `(?P<name>a)`
- `^`, `$`, `\A`, `\z`
- flags: `(?i)` for upper and lower case, `(?m)`, `(?s)`, `(?U)`. With `(?i)`, all forms of a character are the same, as in Unicode: `(?i)k` finds the sign of Kelvin too

RE2 has no references to a group (`\1` in a pattern) and does not look around (`(?=a)`), because they cannot be done in linear time.

Two things of RE2 are missing here: scripts such as `\p{Greek}`, and `\C`. The categories are those of the Unicode tables in Pharo, which are older than those of Go. So `\p{Lu}` does not know the letters that came later. A pattern has at most 10,000 instructions and 250 groups in each other, and repeats a part at most 1,000 times.

## Why this library has its own engine

A rule of a stranger can hold a pattern of a stranger. With an engine that tries one way after the other, `(a+)+b` on 40 characters can take hours. The engines that exist for Pharo were compared first:

| Engine | Why not |
| --- | --- |
| `Regex-Core`, in Pharo | It tries one way after the other, and has another syntax. |
| A binding to PCRE2 | It needs a native library, and tries one way after the other too. |
| The engine of [pharo-jsonpath](https://github.com/Gabriel-Darbord/pharo-jsonpath) | It takes linear time, but RFC 9485 is a small language: no `\d`, no `^`, no groups to extract. |

[pharo-linear-regex](https://github.com/Gabriel-Darbord/pharo-linear-regex) came later. It takes linear time too, and knows more syntax, such as `\p{Greek}`. All of CEL was tried on it in Pharo 14, at the commit `b402df4`, and this library kept its own engine:

- **What is better there.** It searches a text of 100,000 characters about four times faster, and finds the groups of `(a+)+b` in it about a hundred times faster.
- **What is worse there.** A rule reads most patterns once, on a short text. To read a pattern took 6 to 38 times longer. A pattern with `\p{L}` took three to six times the memory, while smaller patterns took about the same or less. CEL took longer to load, and today it needs nothing but Pharo.
- **What would be lost.** The cost of a rule must say how long it runs, also when each pattern is a new one. A rule with 100,000 different patterns, such as `\pL` and a number, ran for 18 seconds before its limit stopped it. With this engine it is less than one second.

The question is open again when that engine reads a short pattern as fast as this one, and can say how large a pattern gets before it builds it.

The engine of this library follows all ways at the same time. `(a+)+b` on 100,000 characters takes a few milliseconds. It was compared with the package `regexp` of Go on 30,000 random patterns. The results are the same, except for patterns near the limits of size, which are not the same.

You can use it without CEL:

```smalltalk
(CELRegex on: '^[a-z]+$') matches: 'abc'. "true"
```
