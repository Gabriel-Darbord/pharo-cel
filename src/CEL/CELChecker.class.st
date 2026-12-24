"
I find the type of every node of a tree before the rule runs, and signal a CELTypeError at the first one that cannot work. I write the type in the node. In a name I write what it stands for, and in a call which overloads can run.

```smalltalk
| environment node |
environment := CELEnvironment new variable: 'names' type: 'list<string>'; yourself.
node := environment parse: 'names.map(n, n.size())'.
(CELChecker for: environment source: 'names.map(n, n.size())') check: node.
node type. ""list<int>""
```
"
Class {
	#name : 'CELChecker',
	#superclass : 'CELNodeVisitor',
	#instVars : [
		'environment',
		'source',
		'matcher',
		'scope',
		'checked'
	],
	#category : 'CEL-Checking',
	#package : 'CEL',
	#tag : 'Checking'
}

{ #category : 'instance creation' }
CELChecker class >> for: anEnvironment source: aString [

	^ self new setEnvironment: anEnvironment source: aString
]

{ #category : 'checking' }
CELChecker >> check: aNode [
	"Write the types into the tree."

	self visit: aNode.
	checked do: [ :each | each type: (matcher final: each type) ]
]

{ #category : 'errors' }
CELChecker >> check: aType is: anExpectedType at: aNode [

	(matcher is: aType assignableTo: anExpectedType) ifFalse: [
			self
				signal: ('This is of type "{1}", but must be of type "{2}"' format: {
							 (matcher final: aType).
							 (matcher final: anExpectedType) })
				at: aNode ]
]

{ #category : 'literals' }
CELChecker >> commonTypeOf: aType and: anotherType [
	"The parts of a list can have different types. The first type is nil if there is none yet."

	aType ifNil: [ ^ anotherType ].
	^ (matcher is: aType assignableTo: anotherType)
		  ifTrue: [ matcher commonTypeOf: aType and: anotherType ]
		  ifFalse: [ CELType dyn ]
]

{ #category : 'scope' }
CELChecker >> declarationFor: aNode [
	"Answer what the whole name stands for, or nil. The longest container comes first."

	| name |
	name := aNode qualifiedName ifNil: [ ^ nil ].
	^ (environment declarationsFor: name) ifEmpty: [ nil ] ifNotEmpty: [ :declarations | declarations first ]
]

{ #category : 'literals' }
CELChecker >> listOf: aType [

	^ matcher checked: (CELType listOf: (matcher resolve: aType))
]

{ #category : 'scope' }
CELChecker >> localTypeOf: aName [
	"Answer nil if there is no such local variable."

	scope reverseDo: [ :each | each key = aName ifTrue: [ ^ each value ] ].
	^ nil
]

{ #category : 'literals' }
CELChecker >> mapFrom: aKeyType to: aValueType [

	^ matcher checked: (CELType mapFrom: (matcher resolve: aKeyType) to: (matcher resolve: aValueType))
]

{ #category : 'calls' }
CELChecker >> overloadsOf: overloads accepting: types [

	^ overloads select: [ :each | each isDeclared and: [ matcher withoutLearning: [ (self typeOf: each with: types) isNotNil ] ] ]
]

{ #category : 'initialization' }
CELChecker >> setEnvironment: anEnvironment source: aString [

	environment := anEnvironment.
	source := aString.
	scope := OrderedCollection new.
	checked := OrderedCollection new.
	matcher := CELTypeMatcher new.
	matcher whenTooLarge: [ self signal: 'The types are too large' at: checked last ]
]

{ #category : 'errors' }
CELChecker >> signal: aProblem at: aNode [

	^ CELTypeError signalIn: source at: aNode position problem: aProblem
]

{ #category : 'calls' }
CELChecker >> signalNoOverload: aNode for: types [

	self
		signal: ('"{1}" cannot be applied to ({2})' format: {
					 aNode functionSign.
					 (', ' join: (types collect: [ :type | (matcher final: type) printString ])) })
		at: aNode
]

{ #category : 'errors' }
CELChecker >> signalUndeclared: aName at: aNode [

	self signal: ('"{1}" is not declared' format: { aName }) at: aNode
]

{ #category : 'scope' }
CELChecker >> startsWithLocal: aName [

	^ (self localTypeOf: (aName copyUpTo: $.)) isNotNil
]

{ #category : 'calls' }
CELChecker >> typeOf: anOverload with: types [
	"Answer the type of a call of the overload, or nil if it does not take arguments of these types."

	| variables |
	variables := Dictionary new.
	anOverload parameterTypes
		with: types
		do: [ :parameter :type | (matcher is: type assignableTo: (matcher resolve: parameter parameters: variables)) ifFalse: [ ^ nil ] ].
	^ (matcher resolve: (matcher resolve: anOverload resultType parameters: variables)) in: [ :type |
			  variables do: [ :each | each isOfCall: false ].
			  type ]
]

{ #category : 'calls' }
CELChecker >> typeOfAll: overloads with: types [
	"Several overloads can run, because the type of an argument is not known. So nothing more is learned about it here."

	| results |
	overloads size = 1 ifTrue: [ ^ self typeOf: overloads first with: types ].
	results := overloads collect: [ :each | matcher withoutLearning: [ matcher final: (self typeOf: each with: types) ] ] as: Set.
	^ results size = 1
		  ifTrue: [ results anyOne ]
		  ifFalse: [ CELType dyn ]
]

{ #category : 'fields' }
CELChecker >> typeOfField: aNode [
	"A field of an optional value is an optional value, and so is one that is selected with a question mark."

	| type isOptional |
	type := matcher resolve: (self visit: aNode operand).
	isOptional := type isOptional or: [ aNode isOptional ].
	type := self typeOfField: aNode in: type withoutOptional.
	^ isOptional
		  ifTrue: [ matcher checked: (CELType optionalOf: type) ]
		  ifFalse: [ type ]
]

{ #category : 'fields' }
CELChecker >> typeOfField: aNode in: aType [

	aType isTypeVariable ifTrue: [ matcher is: CELType dyn assignableTo: aType ].
	(aType isDyn or: [ aType isTypeVariable ]) ifTrue: [ ^ CELType dyn ].
	aType isMap ifTrue: [ ^ aType last ].
	aType isObject ifFalse: [ self signal: ('A value of type "{1}" has no fields' format: { (matcher final: aType) }) at: aNode ].
	^ (aType typeOfField: aNode field) ifNil: [
			  self
				  signal: ('The type "{1}" has no field "{2}"' format: {
							   aType.
							   aNode field })
				  at: aNode ]
]

{ #category : 'calls' }
CELChecker >> typeOfOne: aType or: anotherType at: aNode [
	"Answer the type of a value that has one of two types."

	| type |
	type := matcher newVariableOfCall.
	((matcher is: aType assignableTo: type) and: [ matcher is: anotherType assignableTo: type ]) ifFalse: [
			self
				signal: ('Both values must have the same type, and not "{1}" and "{2}"' format: {
							 (matcher final: aType).
							 (matcher final: anotherType) })
				at: aNode ].
	^ matcher resolve: type
]

{ #category : 'visiting' }
CELChecker >> visit: aNode [
	"Answer the type. It can have variables as long as I work."

	| type |
	checked add: aNode.
	type := super visit: aNode.
	aNode type: type.
	^ type
]

{ #category : 'visiting' }
CELChecker >> visit: aNode expecting: aType [

	self check: (self visit: aNode) is: aType at: aNode
]

{ #category : 'visiting' }
CELChecker >> visitBind: aNode [

	| type |
	type := self visit: aNode value.
	^ self with: aNode name type: type do: [ self visit: aNode body ]
]

{ #category : 'visiting' }
CELChecker >> visitBlock: aNode [
	"Each slot can use those before it."

	| names types |
	names := OrderedCollection new.
	types := OrderedCollection new.
	aNode slots do: [ :slot |
			types add: (self withAll: names types: types do: [ self visit: slot ]).
			names add: '@index' , names size printString ].
	^ self withAll: names types: types do: [ self visit: aNode body ]
]

{ #category : 'visiting' }
CELChecker >> visitCall: aNode [

	| function arguments types |
	function := (aNode target ifNotNil: [ :target | target qualifiedName ]) ifNotNil: [ :prefix |
		            environment functionFor: prefix , '.' , aNode function ].
	arguments := function ifNil: [ aNode children ] ifNotNil: [ aNode arguments ].
	function := function ifNil: [ environment functionFor: aNode function ].
	function ifNil: [ self signalUndeclared: aNode function at: aNode ].
	types := arguments collect: [ :each | self visit: each ].
	aNode overloads:
		(self
			 overloadsOf: (function overloadsForMember: arguments size > aNode arguments size arguments: arguments size)
			 accepting: types).
	aNode overloads ifEmpty: [ self signalNoOverload: aNode for: types ].
	^ self typeOfAll: aNode overloads with: types
]

{ #category : 'visiting' }
CELChecker >> visitCollect: aNode [

	^ self withVariablesOf: aNode do: [ :firstType |
			  aNode filter ifNotNil: [ :filter | self visit: filter expecting: CELType bool ].
			  self listOf: (aNode transform ifNil: [ firstType ] ifNotNil: [ :transform | self visit: transform ]) ]
]

{ #category : 'visiting' }
CELChecker >> visitConditional: aNode [

	self visit: aNode condition expecting: CELType bool.
	^ self typeOfOne: (self visit: aNode trueNode) or: (self visit: aNode falseNode) at: aNode falseNode
]

{ #category : 'visiting' }
CELChecker >> visitElement: aNode isOptional: aBoolean [

	| type |
	type := self visit: aNode.
	aBoolean ifFalse: [ ^ type ].
	type := matcher resolve: type.
	type isDyn ifTrue: [ ^ type ].
	self check: type is: (CELType optionalOf: matcher newVariable) at: aNode.
	^ type isOptional
		  ifTrue: [ type first ]
		  ifFalse: [ CELType dyn ]
]

{ #category : 'visiting' }
CELChecker >> visitExpanded: aNode [

	^ self visit: aNode expansion
]

{ #category : 'visiting' }
CELChecker >> visitIdentifier: aNode [

	^ (self localTypeOf: aNode name) ifNil: [
			  (self declarationFor: aNode) ifNil: [ self signalUndeclared: aNode name at: aNode ] ifNotNil: [ :declaration |
					  aNode reference: declaration.
					  declaration type ] ]
]

{ #category : 'visiting' }
CELChecker >> visitList: aNode [

	| type |
	aNode elements withIndexDo: [ :each :index |
		type := self commonTypeOf: type and: (self visitElement: each isOptional: (aNode isOptionalAt: index)) ].
	^ self listOf: (type ifNil: [ matcher newVariable ])
]

{ #category : 'visiting' }
CELChecker >> visitLiteral: aNode [

	^ aNode value celType
]

{ #category : 'visiting' }
CELChecker >> visitLogic: aNode [

	aNode operands do: [ :each | self visit: each expecting: CELType bool ].
	^ CELType bool
]

{ #category : 'visiting' }
CELChecker >> visitMap: aNode [

	| keyType valueType |
	aNode entries do: [ :entry |
			keyType := self commonTypeOf: keyType and: (self visit: entry key).
			valueType := self commonTypeOf: valueType and: (self visitElement: entry value isOptional: entry isOptional) ].
	^ self mapFrom: (keyType ifNil: [ matcher newVariable ]) to: (valueType ifNil: [ matcher newVariable ])
]

{ #category : 'visiting' }
CELChecker >> visitMapEntries: aNode [

	^ self withVariablesOf: aNode do: [ :firstType |
			  | type |
			  aNode filter ifNotNil: [ :filter | self visit: filter expecting: CELType bool ].
			  type := matcher resolve: (self visit: aNode transform).
			  aNode givesEntry
				  ifTrue: [
						  self check: type is: (CELType mapFrom: matcher newVariable to: matcher newVariable) at: aNode transform.
						  type isMap
							  ifTrue: [ type ]
							  ifFalse: [ CELType map ] ]
				  ifFalse: [ self mapFrom: firstType to: type ] ]
]

{ #category : 'visiting' }
CELChecker >> visitOptionalMap: aNode [

	| type bodyType |
	type := matcher resolve: (self visit: aNode target).
	type isTypeVariable ifTrue: [ matcher is: CELType dyn assignableTo: type ].
	type isOptional
		ifTrue: [ type := type first ]
		ifFalse: [
				(type isDyn or: [ type isTypeVariable ]) ifFalse: [ self check: type is: CELType optional at: aNode target ].
				type := CELType dyn ].
	bodyType := self with: aNode name type: type do: [ self visit: aNode body ].
	aNode isFlat ifFalse: [ ^ matcher checked: (CELType optionalOf: (matcher resolve: bodyType)) ].
	^ self typeOfOne: bodyType or: (CELType optionalOf: matcher newVariable) at: aNode body
]

{ #category : 'visiting' }
CELChecker >> visitPresence: aNode [
	"What is asked is not the value of a declared name, so its last part is always a field."

	aNode selection type: (self typeOfField: aNode selection).
	checked add: aNode selection.
	^ CELType bool
]

{ #category : 'visiting' }
CELChecker >> visitQuantifier: aNode [

	self withVariablesOf: aNode do: [ self visit: aNode condition expecting: CELType bool ].
	^ CELType bool
]

{ #category : 'visiting' }
CELChecker >> visitSelect: aNode [

	(aNode qualifiedName isNil or: [ self startsWithLocal: aNode qualifiedName ]) ifFalse: [
			(self declarationFor: aNode) ifNotNil: [ :declaration |
					aNode reference: declaration.
					^ declaration type ] ].
	^ self typeOfField: aNode
]

{ #category : 'visiting' }
CELChecker >> visitStruct: aNode [

	| message |
	message := environment messageNamed: aNode typeName.
	message ifNil: [ self signalUndeclared: aNode typeName at: aNode ].
	aNode entries do: [ :entry |
			| type |
			type := message typeOfField: entry key.
			type ifNil: [
					self
						signal: ('The message "{1}" has no field "{2}"' format: {
									 message name.
									 entry key })
						at: aNode ].
			self check: (self visitElement: entry value isOptional: entry isOptional) is: type at: entry value ].
	aNode reference: message.
	^ message type
]

{ #category : 'scope' }
CELChecker >> with: aName type: aType do: aBlock [

	^ self withAll: { aName } types: { aType } do: aBlock
]

{ #category : 'scope' }
CELChecker >> withAll: names types: types do: aBlock [
	"Answer the value of the block, in which the names are local variables."

	names with: types do: [ :name :type | scope add: name -> type ].
	^ [ aBlock value ] ensure: [ scope removeLast: names size ]
]

{ #category : 'comprehensions' }
CELChecker >> withVariablesOf: aNode do: aBlock [
	"The variables of a macro stand for elements, for keys, or for a key or a position and what is there."

	| type types |
	type := matcher resolve: (self visit: aNode range).
	type isTypeVariable ifTrue: [
			matcher is: CELType dyn assignableTo: type.
			type := CELType dyn ].
	types := type isList
		         ifTrue: [
				         {
					         CELType int.
					         type first } ]
		         ifFalse: [
				         type isMap
					         ifTrue: [ type parameters ]
					         ifFalse: [
							         type isDyn ifFalse: [
								         self signal: ('A macro needs a list or a map, and not "{1}"' format: { (matcher final: type) }) at: aNode range ].
							         {
								         CELType dyn.
								         CELType dyn } ] ].
	aNode variables size = 1 ifTrue: [
			types := { (type isList
				          ifTrue: [ types last ]
				          ifFalse: [ types first ]) } ].
	^ self withAll: aNode variables types: types do: [ aBlock cull: types first ]
]
