"
I say what a rule can use: variables, functions, macros and types. What I do not know, a rule cannot reach. I compile the text of a rule into a CELRule.

```smalltalk
rule := CELEnvironment new
	        variable: 'age' type: 'int';
	        compile: 'age >= 18'.
rule valueWith: { 'age' -> 20 } ""true""
```

- A type is a CELType, or its signature such as `list<string>`.
- `library:` adds the functions, macros and types of a CELLibrary. `CELEnvironment extended` has all the libraries of this package.
- `function:do:` adds one function that is a block.
- `container:` is a prefix for names, as a package is in other languages: with the container `a.b`, the name `x` can stand for `a.b.x`, `a.x` or `x`, in this order.
- `limit:` says what one evaluation can cost.
"
Class {
	#name : 'CELEnvironment',
	#superclass : 'Object',
	#instVars : [
		'container',
		'declarations',
		'types',
		'functions',
		'macros',
		'limit',
		'allowsOptionals',
		'objectTypes',
		'nearestTypes',
		'sizes',
		'estimateLimit',
		'messages'
	],
	#classInstVars : [
		'typeConstants'
	],
	#category : 'CEL-Evaluation',
	#package : 'CEL',
	#tag : 'Evaluation'
}

{ #category : 'private' }
CELEnvironment class >> constantForType: aName [

	| type |
	type := CELType fromString: aName.
	^ CELConstant named: aName type: (CELType typeOf: type) value: type
]

{ #category : 'accessing' }
CELEnvironment class >> defaultLimit [
	"What one evaluation can cost if nobody says something else. Kubernetes takes the same number for one rule."

	^ 1000000
]

{ #category : 'instance creation' }
CELEnvironment class >> extended [
	"Answer an environment with all the libraries of this package."

	^ self new addExtensions
]

{ #category : 'initialization' }
CELEnvironment class >> forgetTypeConstants [

	typeConstants := nil
]

{ #category : 'accessing' }
CELEnvironment class >> typeConstants [
	"The names of types that every rule can use, as in `type(x) == int`. The last name is the only value of an enumeration of Protobuf, whose values are integers."

	^ typeConstants ifNil: [
			  typeConstants := (#( 'bool' 'int' 'uint' 'double' 'string' 'bytes' 'list' 'map' 'type' 'null_type' 'google.protobuf.Timestamp'
			                       'google.protobuf.Duration' ) collect: [ :typeName | typeName -> (self constantForType: typeName) ]) asDictionary.
			  typeConstants
				  at: 'google.protobuf.NullValue.NULL_VALUE'
				  put: (CELConstant named: 'google.protobuf.NullValue.NULL_VALUE' type: CELType int value: 0).
			  typeConstants ]
]

{ #category : 'initialization' }
CELEnvironment >> addExtensions [

	CELLibrary extensions do: [ :library | self library: library ]
]

{ #category : 'declaring' }
CELEnvironment >> addFunction: aFunction [

	functions at: aFunction name put: (aFunction overloads
			 inject: (functions at: aFunction name ifAbsent: [ CELFunction named: aFunction name overloads: #(  ) ])
			 into: [ :function :overload | function with: overload ])
]

{ #category : 'private' }
CELEnvironment >> addMessageType: aType [

	self addType: aType.
	aType describedClass ifNotNil: [ :class | self addType: aType for: class ]
]

{ #category : 'private' }
CELEnvironment >> addObjectTypeFor: aClass named: aName [
	"The type is there before its fields are read, because a field can have the same type."

	| type |
	self checkClass: aClass.
	(self knowsType: aName) ifTrue: [ CELSignatureError signal: ('{1} is declared already' format: { aName }) ].
	aClass allSuperclasses
		detect: [ :each | CELObjectType isDeclaredBy: each ]
		ifFound: [ :superclass | self objectTypeFor: superclass ].
	type := CELObjectType for: aClass named: aName in: self.
	self
		addType: type for: aClass;
		addType: type.
	type readPragmas.
	^ type
]

{ #category : 'declaring' }
CELEnvironment >> addOverload: anOverload [

	self addFunction: (CELFunction named: anOverload functionName overloads: { anOverload })
]

{ #category : 'declaring' }
CELEnvironment >> addType: aType [
	"Rules can name the type."

	types at: aType name asString put: aType.
	declarations at: aType name asString put: (CELConstant named: aType name type: (CELType typeOf: aType) value: aType)
]

{ #category : 'private' }
CELEnvironment >> addType: aType for: aClass [

	objectTypes at: aClass put: aType.
	self linkObjectTypes
]

{ #category : 'accessing' }
CELEnvironment >> allowsOptionals: aBoolean [
	"Whether a rule can use `a.?b`, `a[?b]` and `[?a]`."

	allowsOptionals := aBoolean
]

{ #category : 'looking up' }
CELEnvironment >> candidatesFor: aName [
	"Answer the names that the name can stand for, in the order in which they are tried."

	| prefix |
	aName first = $. ifTrue: [ ^ { aName allButFirst } ].
	container ifEmpty: [ ^ { aName } ].
	prefix := container.
	^ Array streamContents: [ :stream |
			  [ prefix isEmpty ] whileFalse: [
					  stream nextPut: prefix , '.' , aName.
					  prefix := (prefix includes: $.)
						            ifTrue: [ prefix copyUpToLast: $. ]
						            ifFalse: [ '' ] ].
			  stream nextPut: aName ]
]

{ #category : 'private' }
CELEnvironment >> checkClass: aClass [
	"The objects of a class can have one type only."

	(aClass lookupSelector: #asCELValueIn:) methodClass == Object ifFalse: [
		CELSignatureError signal: ('{1} cannot be declared: rules have a type for its objects already' format: { aClass }) ].
	(objectTypes includesKey: aClass) ifTrue: [ CELSignatureError signal: ('{1} is declared already' format: { aClass }) ]
]

{ #category : 'compiling' }
CELEnvironment >> checkCostOf: aRule [

	estimateLimit ifNil: [ ^ self ].
	aRule estimatedCost largest > estimateLimit ifTrue: [ CELCostError signalIn: aRule source cost: aRule estimatedCost limit: estimateLimit ]
]

{ #category : 'compiling' }
CELEnvironment >> compile: aString [
	"Answer a rule, after a check of its types and, with #estimateLimit:, of its cost. Signal a CELCompilationError if the text cannot become one."

	| node rule |
	node := self parse: aString.
	(CELChecker for: self source: aString) check: node.
	rule := CELRule source: aString node: node environment: self.
	self checkCostOf: rule.
	^ rule
]

{ #category : 'compiling' }
CELEnvironment >> compileUnchecked: aString [
	"Answer a rule whose types are only looked at while it runs."

	^ CELRule source: aString node: (self parse: aString) environment: self
]

{ #category : 'declaring' }
CELEnvironment >> constant: aName type: aType value: anObject [

	| type |
	type := self typeFrom: aType.
	declarations at: aName put: (CELConstant
			 named: aName
			 type: type
			 value: (type valueOf: anObject named: aName in: (CELRun of: self bindings: Dictionary new limit: limit)))
]

{ #category : 'accessing' }
CELEnvironment >> container [

	^ container
]

{ #category : 'accessing' }
CELEnvironment >> container: aName [

	container := aName
]

{ #category : 'looking up' }
CELEnvironment >> declarationNamed: aName [

	^ declarations at: aName ifAbsent: [ self class typeConstants at: aName ifAbsent: [ nil ] ]
]

{ #category : 'accessing' }
CELEnvironment >> declarations [
	"The variables, constants and names of types that were added to me, sorted by name."

	^ declarations values sorted: #name ascending
]

{ #category : 'looking up' }
CELEnvironment >> declarationsFor: aName [
	"Answer the variables and constants that the name can stand for."

	^ (self candidatesFor: aName) collect: [ :name | self declarationNamed: name ] thenReject: [ :each | each isNil ]
]

{ #category : 'declaring' }
CELEnvironment >> declare: aClass [
	"Rules can use the objects of the class as its pragmas say: see CELObjectType."

	self objectTypeFor: aClass
]

{ #category : 'declaring' }
CELEnvironment >> declare: aClass as: aName with: aBlock [
	"Rules call the type by another name than that of the class."

	aBlock value: (self addObjectTypeFor: aClass named: aName)
]

{ #category : 'declaring' }
CELEnvironment >> declare: aClass with: aBlock [
	"The block gets the CELObjectType of the class and adds fields and methods to it, beside those of its pragmas."

	aBlock value: (self objectTypeFor: aClass)
]

{ #category : 'limits' }
CELEnvironment >> estimateLimit: anInteger [
	"Refuse to compile a rule whose estimated cost can be more than this."

	estimateLimit := anInteger
]

{ #category : 'declaring' }
CELEnvironment >> function: aSignature cost: aCost do: aBlock [
	"The cost is a number, or a block that gets one array with the sizes of the arguments, such as `[ :sizes | sizes first * 2 ]`. In the block use only `+`, `*`, `min:` and `max:`: the sizes are ranges when the cost is estimated."

	self function: aSignature cost: aCost size: nil do: aBlock
]

{ #category : 'declaring' }
CELEnvironment >> function: aSignature cost: aCost size: aSize do: aBlock [
	"As #function:cost:do:, with a second block that gets the same array. It answers the largest size of the result, for the estimate of the cost of a rule."

	| overload |
	overload := CELSignatureReader readFunction: aSignature types: self typeNames.
	overload
		implementation: (CELBlockImplementation block: aBlock result: overload resultType);
		cost: aCost;
		size: aSize.
	self addOverload: overload
]

{ #category : 'declaring' }
CELEnvironment >> function: aSignature do: aBlock [
	"Add a function such as `string.shout() -> string`. The block gets the arguments as objects of Pharo, and first of all the value on which the function is called."

	self function: aSignature cost: nil do: aBlock
]

{ #category : 'looking up' }
CELEnvironment >> functionFor: aName [
	"Answer the function that the name stands for, or nil."

	(self candidatesFor: aName) do: [ :name | functions at: name ifPresent: [ :function | ^ function ] ].
	^ nil
]

{ #category : 'accessing' }
CELEnvironment >> functions [
	"All functions that rules can call, sorted by name. The operators are among them."

	^ functions values sorted: #name ascending
]

{ #category : 'initialization' }
CELEnvironment >> initialize [

	super initialize.
	container := ''.
	declarations := Dictionary new.
	types := Dictionary new.
	objectTypes := IdentityDictionary new.
	nearestTypes := IdentityDictionary new.
	messages := CELMessageRegistry for: self.
	functions := Dictionary new.
	macros := OrderedCollection withAll: CELMacro standard.
	limit := self class defaultLimit.
	sizes := Dictionary new.
	allowsOptionals := false.
	self
		library: CELStandardLibrary;
		library: CELConversionLibrary;
		library: CELTimeLibrary
]

{ #category : 'private' }
CELEnvironment >> knowsType: aName [

	^ types includesKey: aName asString
]

{ #category : 'declaring' }
CELEnvironment >> library: aLibraryClass [
	"Rules can use the functions, the macros and the types of the library."

	| library |
	library := aLibraryClass default.
	library functions do: [ :function | self addFunction: function ].
	macros addAllFirst: library macros.
	library types do: [ :type | self addType: type ].
	library prepare: self
]

{ #category : 'accessing' }
CELEnvironment >> limit [

	^ limit
]

{ #category : 'accessing' }
CELEnvironment >> limit: anInteger [

	limit := anInteger
]

{ #category : 'private' }
CELEnvironment >> linkObjectTypes [

	nearestTypes := IdentityDictionary new.
	objectTypes keysAndValuesDo: [ :class :type |
		type superType: ((self nearestTypeOf: class superclass) ifNotNil: [ :nearest | nearest asSuperType ]) ]
]

{ #category : 'declaring' }
CELEnvironment >> macro: aMacro [

	macros addFirst: aMacro
]

{ #category : 'looking up' }
CELEnvironment >> messageKindNamed: aName [
	"Answer the CELFieldKind for a message or an enumeration with this full name, or nil."

	^ messages kindNamed: aName
]

{ #category : 'accessing' }
CELEnvironment >> messageNamed: aName [
	"Answer the CELProtobufType or the CELMessageType that the name in a rule stands for, or nil."

	(self candidatesFor: aName) do: [ :name |
		((messages typeNamed: name) ifNil: [ CELMessageType named: name ]) ifNotNil: [ :message | ^ message ] ].
	^ nil
]

{ #category : 'looking up' }
CELEnvironment >> messageTypeNamed: aName [
	"Answer the CELProtobufType with this full name, or nil."

	^ messages typeNamed: aName
]

{ #category : 'private' }
CELEnvironment >> nearestTypeOf: aClass [
	"Answer the type of the class, or of its nearest superclass that has one, or nil."

	aClass ifNil: [ ^ nil ].
	^ objectTypes at: aClass ifAbsent: [ self nearestTypeOf: aClass superclass ]
]

{ #category : 'looking up' }
CELEnvironment >> objectTypeFor: aClass [
	"Answer the type of the objects of the class. A rule sees nothing of them if nothing was declared."

	^ objectTypes at: aClass ifAbsent: [ self addObjectTypeFor: aClass named: aClass name ]
]

{ #category : 'looking up' }
CELEnvironment >> objectTypeOf: anObject [
	"Answer the type of an object of the program. Processes can share me, so what I remember is replaced and never changed."

	| class |
	class := anObject class.
	^ nearestTypes at: class ifAbsent: [
			  | type |
			  type := (self nearestTypeOf: class) ifNil: [ CELType opaque ].
			  nearestTypes := nearestTypes copy
				                  at: class put: type;
				                  yourself.
			  type ]
]

{ #category : 'compiling' }
CELEnvironment >> parse: aString [

	^ CELParser new
		  macros: macros;
		  allowsOptionals: allowsOptionals;
		  parse: aString
]

{ #category : 'declaring' }
CELEnvironment >> removeMacros [
	"Forget the standard macros, `has` too. The macros of the other libraries stay."

	macros := macros reject: [ :macro | CELMacro standard anySatisfy: [ :standard | standard hasSameSignatureAs: macro ] ]
]

{ #category : 'evaluating' }
CELEnvironment >> runWith: aDictionary [

	^ CELRun of: self bindings: aDictionary limit: limit
]

{ #category : 'declaring' }
CELEnvironment >> schema: aSchema [
	"Rules can use the messages and the enumerations of Protobuf that the CELProtobufSchema defines. The types that I make from it are mine alone."

	messages add: aSchema
]

{ #category : 'limits' }
CELEnvironment >> sizeOf: aPath atMost: anInteger [
	"Promise the size of a variable, or of what is inside of it, for the estimate of the cost: `user.roles` for a field, `user.roles.@items` for each element of the list, `@keys` and `@values` for a map."

	sizes at: aPath put: anInteger
]

{ #category : 'limits' }
CELEnvironment >> sizes [

	^ sizes
]

{ #category : 'looking up' }
CELEnvironment >> typeFrom: anObject [
	"Answer the type for a CELType, a class of the program, or a text such as `map<string, int>`."

	^ anObject asCELTypeIn: self
]

{ #category : 'looking up' }
CELEnvironment >> typeNames [

	^ CELTypeNames environment: self types: types
]

{ #category : 'evaluating' }
CELEnvironment >> unpack: anAny in: aRun [
	"Answer the value of CEL for the message in a CELAny, or a CELFailure. The schemas say who can read it."

	^ messages unpack: anAny in: aRun
]

{ #category : 'evaluating' }
CELEnvironment >> valueOf: anObject in: anAny in: aRun [
	"Answer the value of CEL for an object that the application put into a CELAny, or a CELFailure."

	^ messages valueOf: anObject in: anAny in: aRun
]

{ #category : 'declaring' }
CELEnvironment >> variable: aName type: aType [
	"The type is a CELType or a text such as `map<string, int>`."

	declarations at: aName put: (CELVariable named: aName type: (self typeFrom: aType))
]
