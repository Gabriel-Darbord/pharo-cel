# Changelog

## Unreleased

### Added

- **The Common Expression Language**, version 0.27.0 of its specification: a `CELEnvironment` compiles the text of a rule into a `CELRule`, which gives a value for the values of its variables. The official suite passes.
- **Types that are checked before a rule runs.** An error has the line, the column and what is wrong. A rule knows the type of its value.
- **Objects of the program.** A class declares with pragmas which messages a rule can send, and a program can declare them for a class of somebody else. Nothing else can be reached. Dictionaries and parsed JSON work without this.
- **Functions of the program**, as blocks or as a subclass of `CELLibrary`, and macros.
- **The usual extensions**: strings, math, lists, sets, encoders, optional values, comprehensions with two variables, bindings, regular expressions and IP addresses.
- **Limits**: each evaluation has a cost, which is counted while the rule runs and can be estimated before. A rule that costs too much stops, or is refused.
- **`CELRegex`**, a regular expression in the syntax of RE2 that takes linear time.
- **Explanations**: `explainWith:` says part by part why a rule gave its value.
- **Panes for the inspector**: the tree of a rule with types and costs, an explanation, and what an environment has.
- **The Protobuf messages that stand for values**, such as `Int64Value` and `Struct`.
- **Messages of Protobuf.** A `CELProtobufSchema` says which messages and enumerations there are, and how to read them. Rules read, write and compare messages of proto2 and proto3, with presence, defaults, `oneof`, maps, extensions and `google.protobuf.Any`. The messages are objects of your classes, or `CELRecord`s. The types stay in their environment.

### Changed

- **A rule reads a `CELRecord` faster.** The names of its fields are checked in less time.

### Fixed

- **A new version that is loaded over an old one works at once.** What the old version kept for all rules, such as the functions of the libraries, is made again. `CELLibrary reset` is not needed any more, also after a method of a library is changed.
