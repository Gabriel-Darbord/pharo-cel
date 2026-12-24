"
I measure how long rules take for 100,000 objects, beside blocks of Pharo that do the same. The command `tools/benchmark` does it with cel-go. The page docs/speed.md has the results.

```smalltalk
CELBenchmark new report ""a text with a line for each rule""
```
"
Class {
	#name : 'CELBenchmark',
	#superclass : 'Object',
	#instVars : [
		'people',
		'maps'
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

{ #category : 'initialization' }
CELBenchmark >> initialize [

	super initialize.
	people := (1 to: 100000) collect: [ :index | self personAt: index ].
	maps := people collect: [ :person |
			        {
				        ('name' -> person fullName).
				        ('nickname' -> person nickname).
				        ('age' -> person age).
				        ('roles' -> person roles asArray) } asDictionary ]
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

{ #category : 'running' }
CELBenchmark >> report [

	| forObjects forMaps |
	forObjects := CELEnvironment new
		              variable: 'user' type: CELPersonExample;
		              yourself.
	forMaps := CELEnvironment new
		           variable: 'user' type: 'map<string, dyn>';
		           yourself.
	^ String streamContents: [ :stream |
			  self rulesAndBlocks do: [ :each |
					  stream
						  << each key;
						  << ': objects ';
						  print: (self timeOf: (forObjects compile: each key) for: people);
						  << ' ms, maps ';
						  print: (self timeOf: (forMaps compile: each key) for: maps);
						  << ' ms'.
					  each value ifNotNil: [ :block |
							  stream
								  << ', block ';
								  print: (self best: [ people do: block ]);
								  << ' ms' ].
					  stream lf ] ]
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

{ #category : 'private' }
CELBenchmark >> timeOf: aRule for: users [

	| bindings |
	bindings := Dictionary new.
	^ self best: [
			  users do: [ :user |
					  bindings at: 'user' put: user.
					  aRule valueWith: bindings ] ]
]
