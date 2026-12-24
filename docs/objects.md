# Give your objects to a rule

A rule can read objects of your program. Each class declares what a rule can use. A rule can send no other message, and it never gets the object itself.

The examples use two classes, `Person` and `Document`. The tests have them as `CELPersonExample` and `CELDocumentExample`.

## Declare it in the class

Put a pragma in the method:

```
Person >> age
	<celField: 'int'>
	^ age

Person >> fullName
	<celField: 'name' type: 'string'>
	^ firstName , ' ' , lastName

Person >> roles
	<celField: 'list<string>'>
	^ roles

Person >> canEdit: aDocument
	<celMethod: 'canEdit(Document) -> bool'>
	^ aDocument owner = self
```

- `celField:` is for a message without arguments. The field has the name of the message, or another one with `celField:type:`.
- `celMethod:` is for a function that a rule calls on the object. The text gives its name, the types of its arguments and the type of its result. A name with several keywords needs one name here, because CEL has no keywords.
- `celMethod:cost:` says what a call costs: see [Rules of strangers](safety.md).

Then use the class as a type:

```smalltalk
environment := CELEnvironment new
	variable: 'user' type: Person;
	variable: 'document' type: Document;
	yourself.
ada := Person named: 'Ada' age: 36.
notes := Document ownedBy: ada.
rule := environment compile: 'user.name.startsWith("Ada") && user.canEdit(document)'.
rule valueWith: { 'user' -> ada. 'document' -> notes }. "true"
environment compile: 'user.password'. "CELTypeError: Line 1, column 5: The type ""Person"" has no field ""password"""
```

A class that a field or a method names is declared too. A subclass has the fields and the methods of its superclasses.

## Declare it for a class that is not yours

```smalltalk
geometry := CELEnvironment new
	declare: Point with: [ :type |
		type
			field: 'x' type: 'int';
			field: 'height' type: 'int' selector: #y;
			field: 'length' type: 'double' do: [ :point | point r ];
			method: 'plus(Point) -> Point' do: [ :point :other | point + other ] ];
	variable: 'p' type: Point;
	yourself.
(geometry compile: 'p.plus(p).height') valueWith: { 'p' -> (3 @ 4) }. "8"
```

`declare:as:with:` gives the type another name, such as `geometry.Point`.

## What a rule can do with an object

- It reads the declared fields and calls the declared methods.
- `==` tells whether two objects are the same one. The rule never sends `=`.
- `type(user) == Person` works. `string(user)` does not: an object has no text.
- A field whose value is `nil` is not set. `has(user.nickname)` is then false, `user.?nickname` is empty, and `user.nickname` is an error. If `null` is a good answer, declare the field as `string_wrapper`, or with the class of the object.
- If the class declares nothing, a rule can hand over the object and compare it, and nothing else.

A field with another value than its type says is an error when the rule runs.

## What you must take care of

A rule sends only the messages that you declare, but it sends them as often as it wants, up to the limit. So:

- Declare messages that only read. A rule must not change your program.
- Give a cost to a method that is slow.
- Think of what an object leads to. If `Document` declares `owner`, a rule about a document can read all that `Person` declares.

`CELObjectTest>>attempts`, in the tests, lists ways in which somebody could try to reach more. All of them fail, when the types are checked and when they are not.

## Dictionaries and JSON

They need no declaration. A dictionary is a map, and `user.age` reads the key `age`. The keys can be strings or symbols.

```smalltalk
order := STONJSON fromString: '{"total": 120, "lines": [{"sku": "A-1", "count": 2}]}'.
CEL evaluate: 'order.total > 100 && order.lines.all(line, line.count > 0)' with: { 'order' -> order }. "true"
```

A JSON parser of Pharo gives an `Integer` for `120` and a `Float` for `120.0`. In a rule, these are an `int` and a `double`. If a document can have both, write `double(order.total) * 1.2`.
