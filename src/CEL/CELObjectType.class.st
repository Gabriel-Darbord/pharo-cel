"
I am the type of the objects of one class of your program. I have the fields that a rule can read, and the functions that it can call on the objects. A rule reaches nothing else of them.

A class can declare them itself, with pragmas in its methods:

```
Person >> age
	<celField: 'int'>
	^ age

Person >> fullName
	<celField: 'name' type: 'string'>
	^ firstName , ' ' , lastName

Person >> canEdit: aDocument
	<celMethod: 'canEdit(Document) -> bool'>
	^ aDocument owner = self
```

The program can also declare them for a class that it does not own:

```smalltalk
rule := CELEnvironment new
	declare: Point with: [ :type |
		type
			field: 'x' type: 'int';
			field: 'length' type: 'double' do: [ :point | point r ];
			method: 'plus(Point) -> Point' do: [ :point :other | point + other ] ];
	variable: 'p' type: Point;
	compile: 'p.plus(p).x > 4'.
rule valueWith: { 'p' -> (3 @ 4) } ""true""
```

The objects of a subclass have me as their type too, unless their own class was declared.
"
Class {
	#name : 'CELObjectType',
	#superclass : 'CELNullableType',
	#instVars : [
		'describedClass',
		'superType',
		'fields',
		'functions',
		'environment'
	],
	#category : 'CEL-Objects',
	#package : 'CEL',
	#tag : 'Objects'
}

{ #category : 'instance creation' }
CELObjectType class >> for: aClass named: aName in: anEnvironment [

	^ (self named: aName) setClass: aClass environment: anEnvironment
]

{ #category : 'pragmas' }
CELObjectType class >> isDeclaredBy: aClass [
	"Whether the methods of the class say what a rule can use. The methods of its superclasses do not count."

	| readers |
	readers := self pragmaReaders.
	^ aClass methods anySatisfy: [ :method | method pragmas anySatisfy: [ :pragma | readers includesKey: pragma selector ] ]
]

{ #category : 'pragmas' }
CELObjectType class >> pragmaReaders [
	"The pragmas that a class can have in its methods, and the messages that read them."

	^ Dictionary newFrom: {
			  (#celField: -> #selector:field:).
			  (#celField:type: -> #selector:field:type:).
			  (#celMethod: -> #selector:method:).
			  (#celMethod:cost: -> #selector:method:cost:) }
]

{ #category : 'testing' }
CELObjectType >> accepts: aType [

	| type |
	type := aType.
	[ type == self ] whileFalse: [
			(type isNil or: [ type isObject not ]) ifTrue: [ ^ false ].
			type := type superType ].
	^ true
]

{ #category : 'private' }
CELObjectType >> add: anOverload cost: aCost implementation: anImplementation [
	"What a superclass declares is there already: its message goes to my objects too."

	(self inheritedOverloadLike: anOverload) ifNotNil: [ :inherited |
			(anImplementation doesSameAs: inherited implementation) ifTrue: [ ^ self ].
			CELSignatureError signal: ('"{1}" is declared already for a superclass of {2}' format: {
						 inherited.
						 describedClass }) ].
	anOverload
		implementation: anImplementation;
		cost: aCost.
	functions add: anOverload.
	environment addOverload: anOverload
]

{ #category : 'accessing' }
CELObjectType >> asSuperType [
	"The type that the subclasses of my class inherit from."

	^ self
]

{ #category : 'accessing' }
CELObjectType >> describedClass [

	^ describedClass
]

{ #category : 'declaring' }
CELObjectType >> field: aSelector type: aType [
	"A rule reads the field by sending the message of the same name."

	self field: aSelector type: aType selector: aSelector
]

{ #category : 'declaring' }
CELObjectType >> field: aName type: aType do: aBlock [
	"The block gets the object. The type is a CELType, a class, or a text such as `list<string>`."

	fields at: aName asString put: (CELField named: aName asString type: (environment typeFrom: aType) reader: aBlock)
]

{ #category : 'declaring' }
CELObjectType >> field: aName type: aType selector: aSelector [
	"A rule reads the field by sending the message, which must have no argument."

	aSelector numArgs = 0 ifFalse: [
		CELSignatureError signal: ('The message "{1}" of a field cannot have arguments' format: { aSelector }) ].
	self field: aName type: aType do: aSelector asSymbol
]

{ #category : 'accessing' }
CELObjectType >> fieldNamed: aName [
	"Answer a CELField or nil."

	^ fields at: aName ifAbsent: [ superType ifNotNil: [ superType fieldNamed: aName ] ]
]

{ #category : 'accessing' }
CELObjectType >> fields [
	"All my fields, those of the superclasses too, sorted by name."

	| all |
	all := superType
		       ifNil: [ Dictionary new ]
		       ifNotNil: [ (superType fields collect: [ :field | field name -> field ]) asDictionary ].
	^ (all
		   addAll: fields;
		   yourself) values sorted: #name ascending
]

{ #category : 'accessing' }
CELObjectType >> functions [
	"The overloads that rules can call on my objects. Those of the superclasses are not here."

	^ functions
]

{ #category : 'objects' }
CELObjectType >> hasField: aName of: anObject in: aRun [

	^ self withField: aName do: [ :field | field isSetIn: anObject ]
]

{ #category : 'private' }
CELObjectType >> inheritedOverloadLike: anOverload [

	| parameterTypes |
	superType ifNil: [ ^ nil ].
	parameterTypes := anOverload parameterTypes allButFirst.
	^ superType functions
		  detect: [ :each | each functionName = anOverload functionName and: [ each parameterTypes allButFirst = parameterTypes ] ]
		  ifNone: [ superType inheritedOverloadLike: anOverload ]
]

{ #category : 'testing' }
CELObjectType >> isObject [

	^ true
]

{ #category : 'declaring' }
CELObjectType >> method: aSignature cost: aCost do: aBlock [
	"The cost is a number, or a block that gets one array with the sizes of the object and of the arguments: see CELEnvironment>>#function:cost:do:."

	| overload |
	overload := self overloadFrom: aSignature.
	self add: overload cost: aCost implementation: (CELBlockImplementation block: aBlock result: overload resultType)
]

{ #category : 'declaring' }
CELObjectType >> method: aSignature cost: aCost selector: aSelector [
	"The object gets the message with the arguments."

	| overload |
	overload := self overloadFrom: aSignature.
	aSelector numArgs = (overload parameterTypes size - 1) ifFalse: [
			CELSignatureError signal: ('The message "{1}" does not have the arguments of "{2}"' format: {
						 aSelector.
						 aSignature }) ].
	self
		add: overload
		cost: aCost
		implementation: (CELMessageImplementation selector: aSelector asSymbol result: overload resultType)
]

{ #category : 'declaring' }
CELObjectType >> method: aSignature do: aBlock [
	"The signature is such as `canEdit(Document) -> bool`. The block gets the object first, then the arguments."

	self method: aSignature cost: nil do: aBlock
]

{ #category : 'declaring' }
CELObjectType >> method: aSignature selector: aSelector [

	self method: aSignature cost: nil selector: aSelector
]

{ #category : 'objects' }
CELObjectType >> optionalField: aName of: anObject in: aRun [

	^ self withField: aName do: [ :field | field optionalValueOf: anObject in: aRun ]
]

{ #category : 'private' }
CELObjectType >> overloadFrom: aSignature [

	| overload |
	overload := CELSignatureReader readFunction: aSignature types: environment typeNames.
	overload isMember ifTrue: [
		CELSignatureError signal: ('"{1}" must be the name of the method alone, without a type before it' format: { aSignature }) ].
	^ (CELOverload named: overload functionName parameters: { self } , overload parameterTypes result: overload resultType) beMember
]

{ #category : 'declaring' }
CELObjectType >> readPragmas [
	"Add what the methods of my class declare."

	| readers |
	readers := self class pragmaReaders.
	describedClass methods do: [ :method |
		method pragmas do: [ :pragma |
			readers at: pragma selector ifPresent: [ :reader | self perform: reader withArguments: { method selector } , pragma arguments ] ] ]
]

{ #category : 'declaring' }
CELObjectType >> selector: aSelector field: aType [

	self field: aSelector type: aType
]

{ #category : 'declaring' }
CELObjectType >> selector: aSelector field: aName type: aType [

	self field: aName type: aType selector: aSelector
]

{ #category : 'declaring' }
CELObjectType >> selector: aSelector method: aSignature [

	self method: aSignature cost: nil selector: aSelector
]

{ #category : 'declaring' }
CELObjectType >> selector: aSelector method: aSignature cost: aNumber [

	self method: aSignature cost: aNumber selector: aSelector
]

{ #category : 'initialization' }
CELObjectType >> setClass: aClass environment: anEnvironment [

	describedClass := aClass.
	environment := anEnvironment.
	fields := Dictionary new.
	functions := OrderedCollection new
]

{ #category : 'estimating' }
CELObjectType >> shapeWith: aHints [

	^ CELObjectShape type: self hints: aHints
]

{ #category : 'evaluating' }
CELObjectType >> stepForField: aName [

	^ CELObjectFieldStep new
		  field: aName;
		  type: self;
		  yourself
]

{ #category : 'accessing' }
CELObjectType >> superType [
	"The type of the nearest superclass that is declared too, or nil."

	^ superType
]

{ #category : 'accessing' }
CELObjectType >> superType: anObjectType [

	superType := anObjectType
]

{ #category : 'accessing' }
CELObjectType >> typeOfField: aName [

	^ (self fieldNamed: aName) ifNotNil: [ :field | field type ]
]

{ #category : 'values' }
CELObjectType >> valueOf: anObject named: aName in: aRun [
	"Nearly all objects are of the class itself, so that needs no search."

	^ anObject class == describedClass
		  ifTrue: [ CELObject on: anObject type: self ]
		  ifFalse: [ super valueOf: anObject named: aName in: aRun ]
]

{ #category : 'objects' }
CELObjectType >> valueOfField: aName of: anObject in: aRun [

	^ self withField: aName do: [ :field | field valueOf: anObject in: aRun ]
]

{ #category : 'reading' }
CELObjectType >> withField: aName do: aBlock [

	^ (self fieldNamed: aName) ifNil: [ CELFailure noField: aName in: self ] ifNotNil: aBlock
]
