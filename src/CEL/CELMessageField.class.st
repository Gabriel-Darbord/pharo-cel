"
I am one field of a CELProtobufType. My kind knows the values, and I know when there is one.

```smalltalk
schema := CELProtobufSchema new.
schema message: 'shop.Order' do: [ :order | order field: 'id' type: 'string'; optional: 'limit' type: 'int32' default: 10 ].
type := (CELEnvironment new schema: schema) messageNamed: 'shop.Order'.
(type fieldNamed: 'limit') default. ""10""
(type fieldNamed: 'limit') isImplicit. ""false""
(type fieldNamed: 'id') isImplicit ""true""
```

A message that has no value for me answers myself, because nil is a value: it is the null of JSON.

If I am in a `oneof`, my siblings are the other fields of it. When a message has a value for me and for one of them, it is wrong, and I answer a CELFailure.
"
Class {
	#name : 'CELMessageField',
	#superclass : 'Object',
	#instVars : [
		'name',
		'kind',
		'default',
		'isImplicit',
		'isRequired',
		'jsonName',
		'reader',
		'tester',
		'writer',
		'siblings',
		'label'
	],
	#category : 'CEL-Protobuf',
	#package : 'CEL',
	#tag : 'Protobuf'
}

{ #category : 'initialization' }
CELMessageField >> beExtension [
	"In JSON the full name is in brackets."

	jsonName := '[' , name , ']'
]

{ #category : 'reading' }
CELMessageField >> conflictIn: aMessage [
	"Answer a CELFailure if another field of my `oneof` has something too, or nil."

	siblings do: [ :each | (aMessage has: each) ifTrue: [ ^ self conflictWith: each ] ].
	^ nil
]

{ #category : 'reading' }
CELMessageField >> conflictWith: aField [

	^ CELFailure kind: #invalidArgument message: ('The fields "{1}" and "{2}" are both set, but only one of them can be' format: {
				   name.
				   aField name } sort)
]

{ #category : 'accessing' }
CELMessageField >> default [
	"What a rule reads when I am not set: a value, or a CELFailure for a `google.protobuf.Any`."

	^ default ifNil: [ kind default ]
]

{ #category : 'testing' }
CELMessageField >> isImplicit [
	"Whether my default is the same as nothing."

	^ isImplicit
]

{ #category : 'testing' }
CELMessageField >> isRequired [

	^ isRequired
]

{ #category : 'reading' }
CELMessageField >> isSetBy: aRaw in: aRun [
	"Answer whether what the program has is a value, or a CELFailure."

	^ isImplicit not or: [ kind isSetInProgram: aRaw named: label in: aRun ]
]

{ #category : 'accessing' }
CELMessageField >> jsonName [

	^ jsonName
]

{ #category : 'writing' }
CELMessageField >> keptValueFor: aValue in: aRun [
	"Answer the value that a message keeps when a rule writes this one, myself if the field stays without a value, or a CELFailure."

	| value |
	value := kind valueFromRule: aValue named: label in: aRun.
	(value == kind or: [ isImplicit and: [ value isCELValue and: [ kind isDefault: value ] ] ]) ifTrue: [ ^ self ].
	^ value
]

{ #category : 'reading' }
CELMessageField >> keptValueFrom: aRaw in: aRun [
	"Answer the value for what the program has, myself if it is the same as nothing, or a CELFailure."

	| value |
	value := kind valueFromProgram: aRaw named: label in: aRun.
	^ (isImplicit and: [ value isCELValue and: [ kind isDefault: value ] ])
		  ifTrue: [ self ]
		  ifFalse: [ value ]
]

{ #category : 'accessing' }
CELMessageField >> kind [

	^ kind
]

{ #category : 'accessing' }
CELMessageField >> name [

	^ name
]

{ #category : 'reading' }
CELMessageField >> optionalValueOf: aMessage in: aRun [

	| value |
	value := aMessage keptValueOf: self in: aRun.
	value == self ifTrue: [ ^ CELOptional none ].
	value isCELValue ifTrue: [ value := kind read: value in: aRun ].
	^ value isCELValue
		  ifTrue: [ CELOptional with: value ]
		  ifFalse: [ value ]
]

{ #category : 'printing' }
CELMessageField >> printOn: aStream [

	aStream
		<< name;
		<< ': ';
		print: self type
]

{ #category : 'reading' }
CELMessageField >> rawFrom: anObject isTested: aBoolean [
	"Nil is nothing, unless the program says that the field is there and null is a value of it."

	^ (anObject isNil and: [ (aBoolean and: [ kind retainsNull ]) not ])
		  ifTrue: [ self ]
		  ifFalse: [ anObject ]
]

{ #category : 'reading' }
CELMessageField >> rawValueOf: anObject [
	"Answer what an object of the program has for me, myself if that is nothing, or a CELFailure. What went wrong is told to the program only."

	^ [
		  (tester isNil or: [ tester value: anObject ])
			  ifTrue: [ self rawFrom: (reader value: anObject) isTested: tester isNotNil ]
			  ifFalse: [ self ] ]
		  on: CELInterruption errorsOfTheProgram
		  do: [ :error | CELFailure kind: #functionError message: label , ' could not be read' cause: error ]
]

{ #category : 'initialization' }
CELMessageField >> setDefault: anObject in: aRun [
	"The default of the definition must be a value that the field can have."

	default := kind valueFromProgram: anObject named: label in: aRun.
	default isCELValue ifFalse: [
			CELSignatureError signal: ('The default of the field "{1}" is wrong: {2}' format: {
						 name.
						 default messageText }) ]
]

{ #category : 'initialization' }
CELMessageField >> setDefinition: aDefinition kind: aKind [

	name := aDefinition name.
	kind := aKind.
	label := 'The field "' , name , '"'.
	isImplicit := aDefinition isImplicit and: [ aKind hasPresence not ].
	isRequired := aDefinition isRequired.
	jsonName := aDefinition jsonName.
	reader := aDefinition reader.
	tester := aDefinition tester.
	writer := aDefinition writerBlock.
	siblings := #(  )
]

{ #category : 'initialization' }
CELMessageField >> setSiblings: fields [

	siblings := fields
]

{ #category : 'estimating' }
CELMessageField >> shapeOfDefault [

	^ default ifNil: [ kind shapeOfDefault ] ifNotNil: [ CELShape ofLiteral: default ]
]

{ #category : 'estimating' }
CELMessageField >> shapeOfWritten: aShape [
	"A rule can write null or nothing, so the default is possible too."

	^ (kind shapeOfWritten: aShape) or: self shapeOfDefault
]

{ #category : 'estimating' }
CELMessageField >> shapeWith: aHints [
	"A default text can be longer than what the program promised."

	| shape |
	shape := kind shapeWith: aHints.
	^ default ifNil: [ shape ] ifNotNil: [ shape or: (CELShape ofLiteral: default) ]
]

{ #category : 'accessing' }
CELMessageField >> siblings [
	"The other fields of my `oneof`."

	^ siblings
]

{ #category : 'accessing' }
CELMessageField >> type [
	"The type that a rule sees."

	^ kind type
]

{ #category : 'reading' }
CELMessageField >> valueOf: aMessage in: aRun [
	"Answer what a rule reads, or a CELFailure."

	| value |
	value := aMessage keptValueOf: self in: aRun.
	value == self ifTrue: [ ^ self default ].
	^ value isCELValue
		  ifTrue: [ kind read: value in: aRun ]
		  ifFalse: [ value ]
]

{ #category : 'writing' }
CELMessageField >> write: anObject into: aMessage [
	"Answer the message of the program, or a CELFailure."

	^ [
		  writer value: aMessage value: anObject.
		  aMessage ]
		  on: CELInterruption errorsOfTheProgram
		  do: [ :error | CELFailure kind: #functionError message: label , ' could not be written' cause: error ]
]
