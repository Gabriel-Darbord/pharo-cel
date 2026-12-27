"
I am one random expression, with what cel-go says about it. The command `differential` in `tools/` writes a file with one of me on each line.

I ask that both refuse the expression, or that both give it the same type and the same value, or an error of the same kind. The two libraries word their errors in different ways, so I sort the messages of cel-go by the words in them. A difference has a kind, and the page docs/conformance.md judges each kind.

```
CELComparedCase reportOf: 'expected.jsonl' asFileReference ""a text with the number of differences of each kind""
```
"
Class {
	#name : 'CELComparedCase',
	#superclass : 'Object',
	#instVars : [
		'json'
	],
	#category : 'CEL-Tests-Conformance',
	#package : 'CEL-Tests',
	#tag : 'Conformance'
}

{ #category : 'comparing' }
CELComparedCase class >> casesIn: aFileReference [

	^ aFileReference readStreamDo: [ :stream |
		  Array streamContents: [ :cases | [ stream atEnd ] whileFalse: [ cases nextPut: (self fromJSON: stream nextLine) ] ] ]
]

{ #category : 'comparing' }
CELComparedCase class >> differencesIn: aCollection [
	"Answer the differences of the cases: for each kind the cases with what is different."

	| shared differences |
	shared := self sharedEnvironment.
	differences := Dictionary new.
	aCollection do: [ :case |
			(case problemIn: shared) ifNotNil: [ :problem |
				(differences at: problem key ifAbsentPut: [ OrderedCollection new ]) add: case -> problem value ] ].
	^ differences
]

{ #category : 'accessing' }
CELComparedCase class >> differencesOfErrors [
	"Where this library refuses something that cel-go accepts: the kind of our error, a part of its message, and what is different."

	^ #( #( repeatedKey '' 'cel-go keeps the last of two equal keys' ) #( unsupportedKey '' 'cel-go accepts more types of keys' )
	     #( indexOutOfBounds 'outside of a text' 'cel-go accepts positions after the end of a text' )
	     #( invalidArgument 'NaN has no order' 'cel-go words the error of NaN in two ways' )
	     #( invalidArgument 'The regular expression is wrong' 'cel-go does not read a pattern that it does not need' )
	     #( noSuchOverload 'has no elements' 'cel-go finds no elements in an empty text, we refuse every text' )
	     #( noSuchOverload '"<" cannot' 'cel-go compares NaN with values of all types' )
	     #( noSuchOverload '"<=" cannot' 'cel-go compares NaN with values of all types' )
	     #( noSuchOverload '">" cannot' 'cel-go compares NaN with values of all types' )
	     #( noSuchOverload '">=" cannot' 'cel-go compares NaN with values of all types' )
	     #( noSuchOverload '"-" cannot be applied to (google.protobuf.Duration)'
	        'cel-go can negate a duration' ) )
]

{ #category : 'instance creation' }
CELComparedCase class >> fromJSON: aString [

	^ self new setJSON: (STONJSON fromString: aString)
]

{ #category : 'accessing' }
CELComparedCase class >> kinds [
	"Words of the messages of cel-go, the first one that fits counts."

	^ {
		  ('no such overload' -> #noSuchOverload).
		  ('expected iterable type' -> #noSuchOverload).
		  ('unsupported comprehension range type' -> #noSuchOverload).
		  ('is not optional' -> #noSuchOverload).
		  ('from non-optional value' -> #noSuchOverload).
		  ('invalid qualifier type' -> #noSuchOverload).
		  ('unsupported index type' -> #noSuchOverload).
		  ('no such key' -> #noSuchKey).
		  ('no such attribute' -> #unboundVariable).
		  ('division by zero' -> #divisionByZero).
		  ('modulus by zero' -> #modulusByZero).
		  ('overflow' -> #overflow).
		  ('out of bounds' -> #indexOutOfBounds).
		  ('join: invalid input' -> #noSuchOverload).
		  ('index out of range' -> #indexOutOfBounds).
		  ('invalid substring range' -> #indexOutOfBounds).
		  ('already exists' -> #repeatedKey) }
]

{ #category : 'accessing' }
CELComparedCase class >> partsWithoutType [
	"Parts of an expression that can stand for any type."

	^ #( '[]' '{}' 'optional.none()' '.value()' 'dyn(' )
]

{ #category : 'accessing' }
CELComparedCase class >> refusalsOfConstants [
	"Parts of the messages of cel-go about a constant that is wrong. This library says it when the rule runs."

	^ #( 'invalid cidr argument' 'invalid ip argument' 'supplied to string.format' )
]

{ #category : 'comparing' }
CELComparedCase class >> reportOf: aFileReference [
	"How often each kind of difference is there, and all the cases of a kind that nothing explains."

	| cases differences |
	cases := self casesIn: aFileReference.
	differences := self differencesIn: cases.
	^ String streamContents: [ :stream |
			  stream print: cases size.
			  stream
				  << ' expressions';
				  cr.
			  (differences associations sorted: [ :each | each value size ] descending) do: [ :kind |
					  stream print: kind value size.
					  stream
						  space;
						  << kind key;
						  cr.
					  (self unexplainedKinds includes: kind key) ifTrue: [
							  kind value do: [ :each |
									  stream
										  tab;
										  << each key expression;
										  cr;
										  tab;
										  tab;
										  << each value;
										  cr ] ] ] ]
]

{ #category : 'accessing' }
CELComparedCase class >> sharedEnvironment [
	"The variables that the expressions use."

	| shared |
	shared := CELEnvironment extended.
	#( 'i' 'int' 'j' 'int' 'u' 'uint' 'd' 'double' 'e' 'double' 's' 'string' 't' 'string' 'b' 'bytes' 'p' 'bool' 'q' 'bool' 'at' 'timestamp'
	   'dur' 'duration' 'x' 'dyn' 'li' 'list<int>' 'ls' 'list<string>' 'ld' 'list<dyn>' 'm' 'map<string,int>' 'md' 'map<string,dyn>'
	   'mi' 'map<int,string>' 'o' 'optional_type<int>' ) pairsDo: [ :variable :type | shared variable: variable type: type ].
	^ shared
]

{ #category : 'comparing' }
CELComparedCase class >> unexplainedKinds [
	"The differences that somebody must look at. The page docs/conformance.md explains all the others."

	^ #( 'other type' 'other value' 'other error' 'only we refuse' 'only cel-go refuses' 'only we fail' 'only cel-go fails'
	     'only ours is unknown' 'only theirs is unknown' )
]

{ #category : 'testing' }
CELComparedCase >> agreesWith: aFailure [
	"For cel-go a text with too many digits is no number, for us the number does not fit. Every wrong index of a list has the same text there."

	| message |
	message := json at: 'error' ifAbsent: [ ^ false ].
	(message includesSubstring: 'type conversion error from ''string''') ifTrue: [
		^ #( overflow invalidArgument ) includes: aFailure kind ].
	(message includesSubstring: 'unsupported index value') ifTrue: [ ^ #( indexOutOfBounds invalidArgument ) includes: aFailure kind ].
	^ (self kindOf: message) == aFailure kind
]

{ #category : 'private' }
CELComparedCase >> bindingsIn: anEnvironment [
	"The values are literals. A name that is not known gets no value here, as in cel-go."

	| bindings |
	bindings := Dictionary new.
	(json at: 'values' ifAbsent: [ Dictionary new ]) keysAndValuesDo: [ :name :text |
		bindings at: name put: ((anEnvironment compile: text) celValueIn: (anEnvironment runWith: Dictionary new)) ].
	(json at: 'unknown' ifAbsent: [ #(  ) ]) do: [ :name | bindings at: name put: (CELUnknown named: name) ].
	^ bindings
]

{ #category : 'running' }
CELComparedCase >> costIn: shared [
	"Answer an association with the cost of the rule and its estimate, or nil if the rule is refused."

	| environment rule run |
	environment := self environmentIn: shared.
	rule := [ environment compile: self expression ]
		        on: CELSyntaxError , CELTypeError
		        do: [ ^ nil ].
	run := environment runWith: (self bindingsIn: environment).
	[ rule celValueIn: run ]
		on: CELInterruption
		do: [ :interruption | interruption result ].
	^ run spent -> rule estimatedCost
]

{ #category : 'private' }
CELComparedCase >> describe: aFailure [

	^ '{1} instead of {2}' format: {
			  aFailure printString.
			  (json at: 'error' ifAbsent: [ 'a value' ]) }
]

{ #category : 'private' }
CELComparedCase >> environmentIn: shared [
	"The argument is what #sharedEnvironment of my class answers."

	^ shared
]

{ #category : 'accessing' }
CELComparedCase >> expression [

	^ json at: 'expr'
]

{ #category : 'testing' }
CELComparedCase >> hasOnlyTypeOfValue [
	"Whether the file has only the name of the type of the value, because JSON has no form for it."

	^ json includesKey: 'text'
]

{ #category : 'testing' }
CELComparedCase >> hasTime [

	^ #( 'timestamp(' 'duration(' 'dur' 'at' ) anySatisfy: [ :each | self expression includesSubstring: each ]
]

{ #category : 'testing' }
CELComparedCase >> is: aType emptierThan: anotherType [
	"Whether aType says null, or a type that says less or more, where the other one says something else."

	aType == CELType null ifTrue: [ ^ true ].
	(self is: aType looserThan: anotherType) | (self is: anotherType looserThan: aType) ifTrue: [ ^ true ].
	^ aType name = anotherType name and: [
			  (1 to: aType parameters size) allSatisfy: [ :index |
				  self is: (aType parameters at: index) emptierThan: (anotherType parameters at: index) ] ]
]

{ #category : 'private' }
CELComparedCase >> is: aType looserThan: anotherType [
	"Whether aType says less, but nothing else. All types of types count as one."

	aType == CELType dyn ifTrue: [ ^ true ].
	aType name = anotherType name ifFalse: [ ^ false ].
	aType name = 'type' ifTrue: [ ^ true ].
	^ (1 to: aType parameters size) allSatisfy: [ :index |
		  self is: (aType parameters at: index) looserThan: (anotherType parameters at: index) ]
]

{ #category : 'accessing' }
CELComparedCase >> json [

	^ json
]

{ #category : 'private' }
CELComparedCase >> kindOf: aMessage [
	"The kind that this library gives to an error with this message."

	self class kinds do: [ :each | (aMessage includesSubstring: each key) ifTrue: [ ^ each value ] ].
	^ #invalidArgument
]

{ #category : 'running' }
CELComparedCase >> kindOfMissingFailure: aMessage [
	"Why cel-go fails where this library has a value."

	(aMessage includesSubstring: 'unsupported index value') ifTrue: [
		^ 'cel-go refuses an index that is no int, for us the list has no such element' ].
	(aMessage includesSubstring: 'math.@m') ifTrue: [ ^ 'cel-go does not know that a value of the type dyn is a list' ].
	^ (aMessage = 'integer overflow' and: [ self hasTime ])
		  ifTrue: [ 'cel-go has no durations of more than 292 years' ]
		  ifFalse: [ 'only cel-go fails' ]
]

{ #category : 'printing' }
CELComparedCase >> printOn: aStream [

	super printOn: aStream.
	aStream << '(' << self expression << ')'
]

{ #category : 'running' }
CELComparedCase >> problemIn: shared [
	"Answer nil if both agree, or an association with the kind of the difference and a text."

	| environment rule |
	environment := self environmentIn: shared.
	rule := [ environment compile: self expression ]
		        on: CELSyntaxError , CELTypeError
		        do: [ :error | ^ self problemOfRefusal: error ].
	json at: 'refused' ifPresent: [ :message | ^ self problemOfAcceptedRule: message ].
	^ self problemOfRule: rule in: environment
]

{ #category : 'running' }
CELComparedCase >> problemOfAcceptedRule: aMessage [
	"cel-go gives the type of the first function that fits to a part whose type nothing says, such as an element of `[]`."

	self class refusalsOfConstants
		detect: [ :each | aMessage includesSubstring: each ]
		ifFound: [ ^ 'cel-go reads constants before it runs' -> aMessage ].
	(aMessage includesSubstring: '''optional_type(null)''') ifTrue: [
		^ 'cel-go does not take null for an optional value' -> aMessage ].
	^ ((self class partsWithoutType anySatisfy: [ :each | self expression includesSubstring: each ])
		   ifTrue: [ 'cel-go chooses a type that nothing says' ]
		   ifFalse: [ 'only cel-go refuses' ]) -> aMessage
]

{ #category : 'running' }
CELComparedCase >> problemOfFailure: aFailure [

	(self agreesWith: aFailure) ifTrue: [ ^ nil ].
	self class differencesOfErrors do: [ :each |
			(aFailure kind == each first and: [ aFailure messageText includesSubstring: each second ]) ifTrue: [
				^ each third -> (self describe: aFailure) ] ].
	self problemOfTypeAsValue ifNotNil: [ :kind | ^ kind -> (self describe: aFailure) ].
	(json includesKey: 'unknown') ifTrue: [ ^ 'cel-go answers the unknown part, we the error' -> (self describe: aFailure) ].
	json at: 'error' ifAbsent: [ ^ 'only we fail' -> aFailure printString ].
	((self kindOf: (json at: 'error')) == #noSuchKey and: [ aFailure kind == #noSuchOverload ]) ifTrue: [
		^ 'cel-go looks for a key in a value that has none' -> (self describe: aFailure) ].
	^ 'other error' -> (self describe: aFailure)
]

{ #category : 'running' }
CELComparedCase >> problemOfRefusal: anError [

	(json includesKey: 'refused') ifTrue: [ ^ nil ].
	^ ((anError messageText includesSubstring: 'optional_type<dyn>')
		   ifTrue: [ 'cel-go says dyn for a part of null' ]
		   ifFalse: [ 'only we refuse' ]) -> anError messageText
]

{ #category : 'running' }
CELComparedCase >> problemOfResultOf: aRule in: aRun [

	| result |
	result := [ aRule celValueIn: aRun ]
		          on: CELInterruption
		          do: [ :interruption | interruption result ].
	result isCELValue ifTrue: [ ^ self problemOfValue: result in: aRun ].
	^ result isUnknown
		  ifTrue: [ self problemOfUnknown: result ]
		  ifFalse: [ self problemOfFailure: result ]
]

{ #category : 'running' }
CELComparedCase >> problemOfRule: aRule in: anEnvironment [

	^ (self problemOfResultOf: aRule in: (anEnvironment runWith: (self bindingsIn: anEnvironment))) ifNil: [
		  self problemOfType: aRule type in: anEnvironment ]
]

{ #category : 'running' }
CELComparedCase >> problemOfType: aType in: anEnvironment [

	| expected kind |
	expected := CELConformanceValues typeFrom: (json at: 'type') in: anEnvironment.
	expected printString = aType printString ifTrue: [ ^ nil ].
	kind := (self is: aType looserThan: expected)
		        ifTrue: [ 'our type says less' ]
		        ifFalse: [
				        (self is: expected looserThan: aType)
					        ifTrue: [ 'cel-go''s type says less' ]
					        ifFalse: [
							        (self is: expected emptierThan: aType)
								        ifTrue: [ 'cel-go says null where a value can be null or something else' ]
								        ifFalse: [ 'other type' ] ] ].
	^ kind -> ('{1} instead of {2}' format: {
			   aType.
			   expected })
]

{ #category : 'running' }
CELComparedCase >> problemOfTypeAsValue [
	"What cel-go cannot do with a type that is a value, or nil."

	| message |
	message := json at: 'error' ifAbsent: [ ^ nil ].
	(message includesSubstring: 'reference to undefined type') ifTrue: [ ^ 'cel-go cannot give a name to a type' ].
	(message includesSubstring: 'invalid qualifier type: *types.Type') ifTrue: [ ^ 'cel-go cannot use a type as a key' ].
	(message includesSubstring: 'hash of unhashable type') ifTrue: [ ^ 'cel-go accepts more types of keys' ].
	^ nil
]

{ #category : 'running' }
CELComparedCase >> problemOfUnknown: anUnknown [

	(json includesKey: 'isUnknown') ifTrue: [ ^ nil ].
	^ (self problemOfTypeAsValue ifNil: [ 'only ours is unknown' ]) -> (self describe: anUnknown)
]

{ #category : 'running' }
CELComparedCase >> problemOfValue: aValue in: aRun [

	self problemOfTypeAsValue ifNotNil: [ :kind | ^ kind -> (json at: 'error') ].
	json at: 'error' ifPresent: [ :message | ^ (self kindOfMissingFailure: message) -> message ].
	"The text of a type or of an optional value is for people, there is nothing to compare."
	json at: 'text' ifPresent: [ :text | ^ nil ].
	^ json
		  at: 'value'
		  ifPresent: [ :expected |
				  (CELConformanceValues is: aValue sameAs: (CELConformanceValues valueFrom: expected) in: aRun) ifFalse: [
					  'other value' -> aValue printString ] ]
		  ifAbsent: [ 'only theirs is unknown' -> aValue printString ]
]

{ #category : 'initialization' }
CELComparedCase >> setJSON: aDictionary [

	json := aDictionary
]
