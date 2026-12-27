"
I measure how long rules take for 100,000 objects, and how much memory they allocate, beside blocks of Pharo that do the same. The command `tools/benchmark` does it with cel-go. The page docs/speed.md has the results.

A rule reads the same people in four ways: as objects of a class that is declared, as dictionaries, as objects of a class that stands for a message of Protobuf, and as a CELRecord of such a message.

```
CELBenchmark new report ""a text with some lines for each rule""
```
"
Class {
	#name : 'CELBenchmark',
	#superclass : 'Object',
	#instVars : [
		'people',
		'maps',
		'records'
	],
	#category : 'CEL-Tests-Benchmarks',
	#package : 'CEL-Tests',
	#tag : 'Benchmarks'
}

{ #category : 'private' }
CELBenchmark >> best: aBlock [
	"Answer the milliseconds of the fastest of five runs."

	^ ((1 to: 5) collect: [ :run |
			   Smalltalk garbageCollectMost.
			   aBlock timeToRun asMilliSeconds ]) min
]

{ #category : 'private' }
CELBenchmark >> environmentWithUser: aType [

	^ CELEnvironment new
		  variable: 'user' type: aType;
		  yourself
]

{ #category : 'private' }
CELBenchmark >> fieldsOf: aPerson [

	^ {
		  ('name' -> aPerson fullName).
		  ('nickname' -> aPerson nickname).
		  ('age' -> aPerson age).
		  ('roles' -> aPerson roles asArray) }
]

{ #category : 'initialization' }
CELBenchmark >> initialize [

	super initialize.
	people := (1 to: 100000) collect: [ :index | self personAt: index ].
	maps := people collect: [ :person | (self fieldsOf: person) asDictionary ].
	records := people collect: [ :person | CELRecord type: 'shop.Person' fields: (self fieldsOf: person) ]
]

{ #category : 'measuring' }
CELBenchmark >> measure: aBlock on: aStream [
	"The memory is what one object takes in the fastest run. Only that of this image counts."

	| allocated milliseconds |
	milliseconds := self best: aBlock.
	allocated := Smalltalk vm parameterAt: 34.
	aBlock value.
	allocated := (Smalltalk vm parameterAt: 34) - allocated.
	aStream
		print: milliseconds;
		<< ' ms, ';
		print: allocated // people size;
		<< ' bytes for each';
		lf
]

{ #category : 'measuring' }
CELBenchmark >> measureRule: aString of: anEnvironment for: users on: aStream [

	| rule bindings |
	rule := anEnvironment compile: aString.
	bindings := Dictionary new.
	self
		measure: [
				users do: [ :user |
						bindings at: 'user' put: user.
						rule valueWith: bindings ] ]
		on: aStream
]

{ #category : 'private' }
CELBenchmark >> messageEnvironmentFor: aClass [
	"An environment where the user is a message of Protobuf. Its objects are of the class, or records if the class is nil."

	| schema |
	schema := CELProtobufSchema new.
	schema message: 'shop.Person' do: [ :person |
			| name |
			aClass ifNotNil: [ person class: aClass ].
			name := person field: 'name' type: 'string'.
			aClass ifNotNil: [
					name
						reader: [ :object | object fullName ];
						writer: [ :object :value | object setFirstName: value age: object age ] ].
			person
				field: 'nickname' type: 'string';
				field: 'age' type: 'int64';
				repeated: 'roles' type: 'string' ].
	^ (CELEnvironment new schema: schema)
		  variable: 'user' type: 'shop.Person';
		  yourself
]

{ #category : 'accessing' }
CELBenchmark >> messageRules [
	"Rules that need messages: the presence of a field, a new message, and two messages that are compared."

	^ #( 'has(user.nickname) && user.age != 0' 'shop.Person{name: user.name, age: user.age + 1}'
	     'user == shop.Person{name: user.name, nickname: user.nickname, age: user.age, roles: user.roles}' )
]

{ #category : 'private' }
CELBenchmark >> personAt: anInteger [

	| person |
	person := CELPersonExample new
		          setFirstName: 'P' , anInteger printString age: anInteger \\ 80;
		          nickname: 'nick';
		          yourself.
	person roles add: 'reader'.
	anInteger \\ 3 = 0 ifTrue: [ person roles add: 'editor' ].
	^ person
]

{ #category : 'accessing' }
CELBenchmark >> report [

	| forObjects forMaps forMessages forRecords |
	forObjects := self environmentWithUser: CELPersonExample.
	forMaps := self environmentWithUser: 'map<string, dyn>'.
	forMessages := self messageEnvironmentFor: CELPersonExample.
	forRecords := self messageEnvironmentFor: nil.
	^ String streamContents: [ :stream |
			  self rulesAndBlocks do: [ :each |
					  stream
						  << each key;
						  lf;
						  << '  objects: '.
					  self
						  measureRule: each key
						  of: forObjects
						  for: people
						  on: stream.
					  stream << '  maps: '.
					  self
						  measureRule: each key
						  of: forMaps
						  for: maps
						  on: stream.
					  stream << '  objects as messages: '.
					  self
						  measureRule: each key
						  of: forMessages
						  for: people
						  on: stream.
					  stream << '  records of messages: '.
					  self
						  measureRule: each key
						  of: forRecords
						  for: records
						  on: stream.
					  each value ifNotNil: [ :block |
							  stream << '  block: '.
							  self measure: [ people do: block ] on: stream ] ].
			  self messageRules do: [ :each |
					  stream
						  << each;
						  lf;
						  << '  objects as messages: '.
					  self
						  measureRule: each
						  of: forMessages
						  for: people
						  on: stream.
					  stream << '  records of messages: '.
					  self
						  measureRule: each
						  of: forRecords
						  for: records
						  on: stream ] ]
]

{ #category : 'accessing' }
CELBenchmark >> rulesAndBlocks [
	"The same rules as in `tools/benchmark`. There is no block for the regular expression, because those of Pharo are of another kind."

	^ {
		  ('user.age >= 18' -> [ :user | user age >= 18 ]).
		  ('user.age >= 18 && user.roles.exists(r, r == "editor")'
		   -> [ :user | user age >= 18 and: [ user roles anySatisfy: [ :role | role = 'editor' ] ] ]).
		  ('user.age * 2 + 1 > 30 || user.nickname.startsWith("x")'
		   -> [ :user | user age * 2 + 1 > 30 or: [ user nickname beginsWith: 'x' ] ]).
		  ('user.name.matches("^P[0-9]+ .*$")' -> nil).
		  ('user.age > 3 ? user.roles.map(r, r + "!").size() > 1 : false'
		   -> [ :user | user age > 3 and: [ (user roles collect: [ :role | role , '!' ]) size > 1 ] ]) }
]
