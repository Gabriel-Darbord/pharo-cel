"
I am a random expression about messages of Protobuf, with what cel-go says about it. The command `differential -messages` in `tools/` writes a file with one of me on each line. cel-go works there with messages of the classes that Protobuf generates for Go, and I give the same messages to the library as CELRecords.

The messages are those of the official suite, in proto2 and in proto3, and those of the directory `tools/shop`, which has nothing from the suite. Each expression has a container, and I also compare the overloads that both choose for the calls in it.

```
CELComparedMessageCase reportOf: 'messages.jsonl' asFileReference ""a text with the number of differences of each kind""
```
"
Class {
	#name : 'CELComparedMessageCase',
	#superclass : 'CELComparedCase',
	#category : 'CEL-Tests-Conformance',
	#package : 'CEL-Tests',
	#tag : 'Conformance'
}

{ #category : 'accessing' }
CELComparedMessageCase class >> differencesOfErrors [
	"No key of these expressions is a message, so the index of a message is the name of a field."

	^ super differencesOfErrors
	  , #( #( invalidArgument 'only one of them can be' 'cel-go keeps the last of two fields of a oneof' )
	       #( noSuchField 'is not set, so there is no message' 'cel-go says null for a google.protobuf.Any that is not set' )
	       #( typeMismatch 'is of type "map"' 'cel-go makes a message from a map' )
	       #( noSuchOverload '"[]" cannot be applied to (shop.' 'cel-go reads a field of a message with an index' )
	       #( noSuchOverload '"[]" cannot be applied to (cel.expr.' 'cel-go reads a field of a message with an index' )
	       #( unknownType 'The message type "" is not declared' 'cel-go reads the elements of a list only when it needs them' ) )
]

{ #category : 'private' }
CELComparedMessageCase class >> environmentWithContainer: aString [

	| described |
	described := CELEnvironment extended.
	described schema: CELSchemaFixture all schema.
	aString ifNotEmpty: [ described container: aString ].
	#( 'i' 'int' 'u' 'uint' 'd' 'double' 's' 'string' 'x' 'dyn' 'p' 'bool' ) pairsDo: [ :variable :type |
		described variable: variable type: type ].
	self messageVariables keysAndValuesDo: [ :variable :type | described variable: variable type: type ].
	^ described
]

{ #category : 'accessing' }
CELComparedMessageCase class >> kinds [
	"What is wrong inside of a value counts more than that the field cannot have it. Protobuf for Go writes one of two different spaces after `proto:`, so no text here has that space."

	^ super kinds , {
		  ('unmarshal dynamic any' -> #unknownType).
		  ('UnmarshalNew() failed' -> #unknownType).
		  ('required field' -> #invalidArgument).
		  ('conversion error for' -> #typeMismatch).
		  ('unsupported field type' -> #typeMismatch).
		  ('assigning invalid message type' -> #typeMismatch).
		  ('unsupported field selection target: (structpb.NullValue)' -> #noSuchOverload).
		  ('value type: optional.none() dereference' -> #typeMismatch).
		  ('no such field' -> #noSuchField) }
]

{ #category : 'accessing' }
CELComparedMessageCase class >> messageVariables [
	"The variables that hold a message, with the name of its type."

	^ Dictionary newFromPairs:
		  #( 'two' 'cel.expr.conformance.proto2.TestAllTypes' 'nest' 'cel.expr.conformance.proto2.NestedTestAllTypes'
		     'strict' 'cel.expr.conformance.proto2.TestRequired' 'three' 'cel.expr.conformance.proto3.TestAllTypes'
		     'tree' 'cel.expr.conformance.proto3.NestedTestAllTypes' 'order' 'shop.Order' 'line' 'shop.Order.Line' 'place' 'shop.legacy.Address' )
]

{ #category : 'accessing' }
CELComparedMessageCase class >> sharedEnvironment [
	"An environment for each container, because it belongs to the environment."

	^ (#( '' 'shop' 'shop.legacy' 'cel.expr.conformance.proto2' 'cel.expr.conformance.proto3' ) collect: [ :container |
		   container -> (self environmentWithContainer: container) ]) asDictionary
]

{ #category : 'comparing' }
CELComparedMessageCase class >> unexplainedKinds [

	^ super unexplainedKinds , #( 'other overload' )
]

{ #category : 'private' }
CELComparedMessageCase >> addOverloadsOf: aNode to: aCollection [
	"The words of cel-go for reading an element are no call here."

	((aNode isKindOf: CELCallNode) and: [ (aNode function beginsWith: '_[') not ]) ifTrue: [
		aCollection add: (' | ' join: (aNode overloads collect: [ :each | self textOfOverload: each ] as: Array) sorted) ].
	aNode children do: [ :each | self addOverloadsOf: each to: aCollection ]
]

{ #category : 'private' }
CELComparedMessageCase >> bindingsIn: anEnvironment [

	| bindings |
	bindings := super bindingsIn: anEnvironment.
	(json at: 'messages' ifAbsent: [ Dictionary new ]) keysAndValuesDo: [ :name :fields |
		bindings at: name put: (CELSchemaFixture all recordOf: (self class messageVariables at: name) from: fields) ].
	^ bindings
]

{ #category : 'private' }
CELComparedMessageCase >> environmentIn: shared [

	^ shared at: (json at: 'container' ifAbsent: [ '' ])
]

{ #category : 'testing' }
CELComparedMessageCase >> hasErrorOfAnotherFieldThan: aFailure [
	"The message of cel-go has the full name of the field. A map can have an error in two of its entries, and cel-go has no order for them."

	| message name |
	message := json at: 'error' ifAbsent: [ ^ false ].
	(#( 'field type conversion error' 'unsupported field type' ) anySatisfy: [ :each | message includesSubstring: each ]) ifFalse: [
		^ true ].
	(aFailure messageText beginsWith: 'The field "') ifFalse: [ ^ (self kindOf: message) ~~ #typeMismatch ].
	name := (aFailure messageText substrings: '"') second.
	^ (name beginsWith: 'map_') or: [ (message includesSubstring: '.' , name) not ]
]

{ #category : 'testing' }
CELComparedMessageCase >> is: chosen widerThan: expected [
	"Whether all overloads that cel-go takes are ours too, and some call has a part whose type nothing says."

	(self class partsWithoutType anySatisfy: [ :each | self expression includesSubstring: each ]) ifFalse: [ ^ false ].
	^ chosen size = expected size and: [
		  (chosen with: expected collect: [ :mine :other | (mine splitOn: ' | ') includesAll: (other splitOn: ' | ') ]) allSatisfy: [ :each | each ] ]
]

{ #category : 'testing' }
CELComparedMessageCase >> is: chosen withoutNullOf: expected [
	"Whether cel-go has only more overloads of the types `net.IP` and `net.CIDR`, for a part that is null."

	^ (self expression includesSubstring: 'null') and: [
		  chosen asArray = (expected collect: [ :each |
				   ' | ' join: ((each splitOn: ' | ') reject: [ :overload | #( '(ip)' '(cidr)' ) anySatisfy: [ :end | overload endsWith: end ] ]) ]) ]
]

{ #category : 'testing' }
CELComparedMessageCase >> isAboutField: aFailure [
	"Whether a value does not fit into a field of a message."

	^ #( 'The field "' 'A key of JSON' ) anySatisfy: [ :each | aFailure messageText beginsWith: each ]
]

{ #category : 'running' }
CELComparedMessageCase >> kindOfMissingFailure: aMessage [

	^ (aMessage includesSubstring: 'from ''null_type'' to ''protoreflect.EnumNumber''')
		  ifTrue: [ 'cel-go cannot write null into a list or a map of google.protobuf.NullValue' ]
		  ifFalse: [ super kindOfMissingFailure: aMessage ]
]

{ #category : 'running' }
CELComparedMessageCase >> problemOfAcceptedRule: aMessage [
	"The message ends with the type that the field gets."

	^ (((aMessage copyAfterLast: $p) includesSubstring: 'null') and: [ self expression includes: $? ])
		  ifTrue: [ 'cel-go does not take null for an optional value' -> aMessage ]
		  ifFalse: [ super problemOfAcceptedRule: aMessage ]
]

{ #category : 'running' }
CELComparedMessageCase >> problemOfFailure: aFailure [
	"A message with two errors has no first one. cel-go converts the fields when it has read them all."

	| problem |
	((self agreesWith: aFailure) not and: [ (self isAboutField: aFailure) and: [ self hasErrorOfAnotherFieldThan: aFailure ] ])
		ifTrue: [ ^ 'cel-go says another error of the same message' -> (self describe: aFailure) ].
	problem := super problemOfFailure: aFailure.
	^ (problem isNotNil and: [ problem key = 'only we fail' and: [ aFailure messageText endsWith: 'has no fields' ] ])
		  ifTrue: [ 'cel-go gives an empty optional value for a field of null' -> problem value ]
		  ifFalse: [ problem ]
]

{ #category : 'running' }
CELComparedMessageCase >> problemOfOverloadsOf: aRule [

	| expected chosen |
	expected := json at: 'overloads' ifAbsent: [ ^ nil ].
	chosen := OrderedCollection new.
	self addOverloadsOf: aRule node to: chosen.
	chosen sort.
	chosen asArray = expected ifTrue: [ ^ nil ].
	^ ((self is: chosen widerThan: expected)
		   ifTrue: [ 'cel-go chooses a type that nothing says' ]
		   ifFalse: [
				   (self is: chosen withoutNullOf: expected)
					   ifTrue: [ 'cel-go takes null for the address of a network' ]
					   ifFalse: [ 'other overload' ] ]) -> ('{1} instead of {2}' format: {
			   chosen asArray.
			   expected })
]

{ #category : 'running' }
CELComparedMessageCase >> problemOfRefusal: anError [

	| problem |
	problem := super problemOfRefusal: anError.
	(problem isNil or: [ problem key ~= 'only we refuse' ]) ifTrue: [ ^ problem ].
	(anError messageText endsWith: 'is written twice') ifTrue: [ ^ 'cel-go keeps the last of two equal fields' -> problem value ].
	^ (self expression includesSubstring: 'null')
		  ifTrue: [ 'cel-go says null where a value can be null or something else' -> problem value ]
		  ifFalse: [ problem ]
]

{ #category : 'running' }
CELComparedMessageCase >> problemOfRule: aRule in: anEnvironment [

	^ (super problemOfRule: aRule in: anEnvironment) ifNil: [ self problemOfOverloadsOf: aRule ]
]

{ #category : 'running' }
CELComparedMessageCase >> problemOfUnknown: anUnknown [

	| problem |
	problem := super problemOfUnknown: anUnknown.
	^ (problem isNotNil and: [ problem key = 'only ours is unknown' and: [ self readsUnknownMessage ] ])
		  ifTrue: [ 'cel-go reads a field of an unknown message' -> problem value ]
		  ifFalse: [ problem ]
]

{ #category : 'running' }
CELComparedMessageCase >> problemOfValue: aValue in: aRun [
	"The command writes what an optional value holds."

	^ (json at: 'optional' ifAbsent: [ false ])
		  ifTrue: [
				  aValue celType isOptional
					  ifTrue: [ super problemOfValue: (aValue valueIfNone: [ ^ 'other value' -> aValue printString ]) in: aRun ]
					  ifFalse: [ 'other value' -> aValue printString ] ]
		  ifFalse: [ super problemOfValue: aValue in: aRun ]
]

{ #category : 'testing' }
CELComparedMessageCase >> readsUnknownMessage [
	"cel-go takes an unknown message, such as `{0: order}[i]` without a value for `i`, for a message without fields."

	json at: 'error' ifPresent: [ :message | ^ message includesSubstring: 'unsupported field selection target: (*types.Unknown)' ].
	^ #( '.?' 'has(' ) anySatisfy: [ :each | self expression includesSubstring: each ]
]

{ #category : 'private' }
CELComparedMessageCase >> textOfOverload: anOverload [

	^ '{1}({2})' format: {
			  anOverload functionName.
			  (',' join: (anOverload parameterTypes collect: [ :each | self textOfType: each ])) }
]

{ #category : 'private' }
CELComparedMessageCase >> textOfType: aType [
	"The two libraries give other names to the parameters of a type."

	aType isTypeParameter ifTrue: [ ^ '~' ].
	aType parameters ifEmpty: [
		^ ((aType runtimeName copyReplaceAll: 'google.protobuf.' with: '') copyReplaceAll: 'net.' with: '') asLowercase ].
	^ '{1}<{2}>' format: {
			  aType name.
			  (',' join: (aType parameters collect: [ :each | self textOfType: each ])) }
]
