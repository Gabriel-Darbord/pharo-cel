"
I am the type of the messages of Protobuf that a CELProtobufSchema defines. I belong to one environment: a type that another environment made from the same schema is another type.

```smalltalk
schema := CELProtobufSchema new.
schema message: 'shop.Order' do: [ :order | order field: 'id' type: 'string'; optional: 'limit' type: 'int32' ].
type := (CELEnvironment new schema: schema) messageNamed: 'shop.Order'.
type fields. ""an Array(id: string limit: int)""
type typeOfField: 'limit'. ""int""
type typeOfField: 'color' ""nil""
```

A rule that writes a message asks me, as it asks a CELMessageType, for the values of the fields and then for the message.
"
Class {
	#name : 'CELProtobufType',
	#superclass : 'CELNullableType',
	#instVars : [
		'definition',
		'fields',
		'orderedFields',
		'emptyMessage',
		'hasRequiredFields',
		'isRecursive',
		'fewNames'
	],
	#category : 'CEL-Protobuf',
	#package : 'CEL',
	#tag : 'Protobuf'
}

{ #category : 'instance creation' }
CELProtobufType class >> for: aDefinition [
	"The argument is a CELMessageDefinition."

	^ (self named: aDefinition name) setDefinition: aDefinition
]

{ #category : 'comparing' }
CELProtobufType >> = anObject [
	"The same name can stand for another edition of the message in another environment."

	^ self == anObject
]

{ #category : 'testing' }
CELProtobufType >> accepts: aType [

	^ self == aType
]

{ #category : 'initialization' }
CELProtobufType >> addField: aField [

	self setFields: orderedFields , { aField }
]

{ #category : 'accessing' }
CELProtobufType >> asSuperType [

	^ nil
]

{ #category : 'estimating' }
CELProtobufType >> costOfField: aName with: aShape [
	"A CELRange for what #valueOfField:for:in: spends."

	^ (fields at: aName) kind assignmentCostOf: aShape
]

{ #category : 'accessing' }
CELProtobufType >> describedClass [
	"The class of the application, or nil if my messages are CELRecords."

	^ definition describedClass
]

{ #category : 'accessing' }
CELProtobufType >> emptyMessage [
	"The message without fields. Nobody can change it."

	^ emptyMessage
]

{ #category : 'accessing' }
CELProtobufType >> fieldNamed: aName [
	"Answer a CELMessageField or nil."

	^ fields at: aName ifAbsent: [ nil ]
]

{ #category : 'accessing' }
CELProtobufType >> fields [

	^ orderedFields sorted: #name ascending
]

{ #category : 'initialization' }
CELProtobufType >> forgetReachableTypes [
	"A new field can lead to other messages."

	hasRequiredFields := nil.
	isRecursive := nil
]

{ #category : 'testing' }
CELProtobufType >> hasFieldNamed: aName [

	fewNames ifNil: [ ^ fields includesKey: aName ].
	1 to: fewNames size do: [ :index | (fewNames at: index) = aName ifTrue: [ ^ true ] ].
	^ false
]

{ #category : 'testing' }
CELProtobufType >> hasRequiredFields [
	"Whether a message of mine, or one inside of it, can miss a field that must be there."

	^ hasRequiredFields ifNil: [
			  hasRequiredFields := (self reachableTypes copyWith: self) anySatisfy: [ :type |
				                       type orderedFields anySatisfy: [ :field | field isRequired ] ] ]
]

{ #category : 'comparing' }
CELProtobufType >> hash [

	^ self identityHash
]

{ #category : 'testing' }
CELProtobufType >> isMessageWithFields [
	"Some messages have another form in JSON."

	^ (#( 'google.protobuf.Empty' 'google.protobuf.FieldMask' ) includes: name asString) not
]

{ #category : 'testing' }
CELProtobufType >> isObject [

	^ true
]

{ #category : 'testing' }
CELProtobufType >> isRecursive [
	"Whether a message of mine can be as deep as it likes."

	^ isRecursive ifNil: [
		  isRecursive := (self reachableTypes copyWith: self) anySatisfy: [ :type | type reachableTypes includes: type ] ]
]

{ #category : 'converting' }
CELProtobufType >> jsonOf: aMessage in: aRun [
	"Answer the value of JSON that Protobuf defines for the message, or a CELFailure."

	| keys values |
	name == #'google.protobuf.FieldMask' ifTrue: [ ^ self pathsOf: aMessage in: aRun ].
	keys := OrderedCollection new.
	values := OrderedCollection new.
	aMessage setFieldsIn: aRun do: [ :field :value |
			keys add: field jsonName.
			values add: (aRun require: (field kind jsonFor: value in: aRun)) ].
	^ CELEntriesMap
		  keys: keys asArray
		  values: values asArray
		  ifRepeated: [ CELFailure kind: #repeatedKey message: 'A key is in the map twice' ]
]

{ #category : 'values' }
CELProtobufType >> messageFor: aRecord in: aRun [
	"Answer the message for a CELRecord with my name, or a CELFailure if it has something that I do not know. I look at no more names than I have fields, so this takes no time that a rule can choose."

	aRecord fields keysDo: [ :key | (self hasFieldNamed: key) ifFalse: [ ^ CELFailure noField: key in: self ] ].
	^ CELRecordMessage on: aRecord type: self
]

{ #category : 'accessing' }
CELProtobufType >> orderedFields [
	"The fields in the order of the definition."

	^ orderedFields
]

{ #category : 'converting' }
CELProtobufType >> pathsOf: aMessage in: aRun [
	"A mask is one text in JSON, with the names that the fields have there."

	| paths |
	paths := aRun require: (aMessage celFieldAt: 'paths' in: aRun).
	aRun spend: (paths inject: 0 into: [ :sum :path | sum + path celReadingCost ]).
	^ ',' join: (paths collect: [ :path | CELFieldDefinition jsonNameOf: path ])
]

{ #category : 'accessing' }
CELProtobufType >> reachableTypes [
	"Answer the types of all messages that can be inside of mine, at any depth. I am one of them if my messages can hold each other."

	| reachable waiting |
	reachable := IdentitySet new.
	waiting := OrderedCollection with: self.
	[ waiting isEmpty ] whileFalse: [
			waiting removeFirst orderedFields do: [ :field |
				field kind messageTypes do: [ :type | (reachable includes: type) ifFalse: [ waiting add: (reachable add: type) ] ] ] ].
	^ reachable
]

{ #category : 'initialization' }
CELProtobufType >> setDefinition: aDefinition [
	"The fields come later, because a field can have a type that is not there yet."

	definition := aDefinition.
	fields := Dictionary new.
	orderedFields := #(  ).
	emptyMessage := CELBuiltMessage type: self values: IdentityDictionary new
]

{ #category : 'initialization' }
CELProtobufType >> setFields: aCollection [
	"Most messages have few fields. To compare a name with each of them is faster than to look for it in a dictionary."

	orderedFields := aCollection asArray.
	fields := (orderedFields collect: [ :field | field name -> field ]) asDictionary.
	fewNames := orderedFields size > 8 ifFalse: [ orderedFields collect: [ :field | field name asString ] ]
]

{ #category : 'estimating' }
CELProtobufType >> shapeOfFields: names with: shapes [
	"What is known of the message that a rule writes with these fields."

	| written |
	written := Dictionary new.
	names with: shapes do: [ :each :shape | written at: each put: ((fields at: each) shapeOfWritten: shape) ].
	^ CELBuiltMessageShape type: self shapes: written
]

{ #category : 'estimating' }
CELProtobufType >> shapeWith: aHints [

	^ CELMessageShape type: self hints: aHints
]

{ #category : 'values' }
CELProtobufType >> standInFor: anObject [

	^ CELNativeMessage on: anObject type: self
]

{ #category : 'evaluating' }
CELProtobufType >> stepForField: aName [

	^ CELObjectFieldStep new
		  field: aName;
		  type: self;
		  yourself
]

{ #category : 'accessing' }
CELProtobufType >> superType [
	"No message is a special case of another one."

	^ nil
]

{ #category : 'accessing' }
CELProtobufType >> superType: aType [
	"The classes of messages can inherit from each other, but their types do not."

	
]

{ #category : 'accessing' }
CELProtobufType >> type [
	"The type of the value that a rule gets when it writes me."

	^ self
]

{ #category : 'accessing' }
CELProtobufType >> typeOfField: aName [

	^ (self fieldNamed: aName) ifNotNil: [ :field | field type ]
]

{ #category : 'accessing' }
CELProtobufType >> unknownFieldsOf: anObject [

	^ definition unknownFields ifNotNil: [ :reader | reader value: anObject ]
]

{ #category : 'values' }
CELProtobufType >> valueOf: anObject named: aName in: aRun [

	^ anObject class == definition describedClass
		  ifTrue: [ self standInFor: anObject ]
		  ifFalse: [ super valueOf: anObject named: aName in: aRun ]
]

{ #category : 'evaluating' }
CELProtobufType >> valueOfField: aName for: aValue in: aRun [
	"Answer what a message keeps when a rule writes the value into the field, the CELMessageField itself if that is nothing, or a CELFailure."

	^ (self fieldNamed: aName)
		  ifNil: [ CELFailure noField: aName in: self ]
		  ifNotNil: [ :field | field keptValueFor: aValue in: aRun ]
]

{ #category : 'evaluating' }
CELProtobufType >> valueWith: aDictionary in: aRun [
	"Answer the message with these fields, or a CELFailure if two of them exclude each other. The values are those of #valueOfField:for:in:."

	| values |
	values := IdentityDictionary new.
	aDictionary keysAndValuesDo: [ :key :value |
			| field |
			field := fields at: key.
			value == field ifFalse: [
					field siblings do: [ :other | (values includesKey: other) ifTrue: [ ^ field conflictWith: other ] ].
					values at: field put: value ] ].
	^ CELBuiltMessage type: self values: values
]
