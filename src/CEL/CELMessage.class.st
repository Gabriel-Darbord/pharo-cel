"
I am a message of Protobuf in a running rule. My type knows the fields. My subclasses know where the values are: CELBuiltMessage is one that a rule wrote, CELNativeMessage stands for an object of the program, and CELRecordMessage for a CELRecord.
```smalltalk
schema := CELProtobufSchema new.
schema message: 'shop.Order' do: [ :order | order optional: 'limit' type: 'int32' ].
run := (CELEnvironment new schema: schema) runWith: Dictionary new.
message := (CELRecord type: 'shop.Order' fields: { 'limit' -> 0 }) asCELValueIn: run.
message celHasFieldAt: 'limit' in: run. ""true""
message celFieldAt: 'limit' in: run. ""0""
(message celFieldAt: 'color' in: run) kind ""#noSuchField""
```
Nobody can change me. Each question about a field gives a value, or a CELFailure.
"
Class {
	#name : 'CELMessage',
	#superclass : 'Object',
	#instVars : [
		'type'
	],
	#category : 'CEL-Protobuf',
	#package : 'CEL',
	#tag : 'Protobuf'
}

{ #category : 'values' }
CELMessage >> asCELValueIn: aRun [

	^ self
]

{ #category : 'writing' }
CELMessage >> celDescribeWith: aDescriber [

	aDescriber writeMessage: self
]

{ #category : 'values' }
CELMessage >> celEquals: aValue in: aRun [
	"Two messages are equal if the same fields are set, to equal values. What a library for Protobuf did not understand counts too."

	aValue celType == type ifFalse: [ ^ false ].
	aRun spend: type orderedFields size.
	type orderedFields do: [ :field | (self is: field sameIn: aValue in: aRun) ifFalse: [ ^ false ] ].
	^ self unknownFields = aValue unknownFields
]

{ #category : 'values' }
CELMessage >> celFieldAt: aName in: aRun [

	^ self withField: aName do: [ :field | field valueOf: self in: aRun ]
]

{ #category : 'values' }
CELMessage >> celHasFieldAt: aName in: aRun [

	^ self withField: aName do: [ :field | self isSet: field in: aRun ]
]

{ #category : 'values' }
CELMessage >> celIsZeroIn: aRun [
	"Whether nothing is set in me. The definition says how many fields there are, so this takes no time that a rule can choose."

	^ self unknownFields isNil and: [ type orderedFields noneSatisfy: [ :field | aRun require: (self isSet: field in: aRun) ] ]
]

{ #category : 'converting' }
CELMessage >> celJSONIn: aRun [
	"The fields that are not set are left out."

	^ type jsonOf: self in: aRun
]

{ #category : 'values' }
CELMessage >> celOptionalFieldAt: aName in: aRun [

	^ self withField: aName do: [ :field | field optionalValueOf: self in: aRun ]
]

{ #category : 'converting' }
CELMessage >> celPackedIn: aRun [

	self requireCompleteIn: aRun.
	^ CELAny holding: self named: type runtimeName
]

{ #category : 'values' }
CELMessage >> celType [

	^ type
]

{ #category : 'comparing' }
CELMessage >> is: aField sameIn: aMessage in: aRun [
	"The sizes are compared before the elements are read."

	| kind mine other isSet |
	kind := aField kind.
	mine := aRun require: (self rawValueOf: aField).
	other := aRun require: (aMessage rawValueOf: aField).
	isSet := mine ~~ aField and: [ aRun require: (self isSet: aField by: mine in: aRun) ].
	isSet = (other ~~ aField and: [ aRun require: (aMessage isSet: aField by: other in: aRun) ]) ifFalse: [ ^ false ].
	isSet ifFalse: [ ^ true ].
	(kind partsOf: mine) = (kind partsOf: other) ifFalse: [ ^ false ].
	^ kind
		  is: (aRun require: (self keptValueOf: aField from: mine in: aRun))
		  sameAs: (aRun require: (aMessage keptValueOf: aField from: other in: aRun))
		  in: aRun
]

{ #category : 'reading' }
CELMessage >> isSet: aField by: aRaw in: aRun [
	"Answer true, false or a CELFailure."

	^ self subclassResponsibility
]

{ #category : 'testing' }
CELMessage >> isSet: aField in: aRun [
	"Answer true, false or a CELFailure."

	| raw |
	raw := self rawValueOf: aField.
	raw == aField ifTrue: [ ^ false ].
	^ raw isCELValue
		  ifTrue: [ self isSet: aField by: raw in: aRun ]
		  ifFalse: [ raw ]
]

{ #category : 'reading' }
CELMessage >> keptValueOf: aField from: aRaw in: aRun [
	"Answer a value of CEL, the field itself if it is not set, or a CELFailure."

	^ self subclassResponsibility
]

{ #category : 'reading' }
CELMessage >> keptValueOf: aField in: aRun [

	| raw |
	raw := self rawValueOf: aField.
	^ (raw == aField or: [ raw isCELValue not ])
		  ifTrue: [ raw ]
		  ifFalse: [ self keptValueOf: aField from: raw in: aRun ]
]

{ #category : 'printing' }
CELMessage >> printOn: aStream [

	super printOn: aStream.
	aStream << '('.
	aStream print: type.
	aStream << ')'
]

{ #category : 'reading' }
CELMessage >> rawValueOf: aField [
	"Answer what I have for the field before anything is converted, the field itself if that is nothing, or a CELFailure."

	^ self subclassResponsibility
]

{ #category : 'converting' }
CELMessage >> requireCompleteIn: aRun [
	"Protobuf cannot write a message without its required fields."

	type hasRequiredFields ifFalse: [ ^ self ].
	self setFieldsIn: aRun do: [ :field :value | field kind requireComplete: value in: aRun ]
]

{ #category : 'converting' }
CELMessage >> setFieldsIn: aRun do: aBlock [
	"The block gets each field that is set, and the value that I keep for it. The rule stops if one of them cannot be read."

	aRun spend: type orderedFields size.
	type orderedFields do: [ :field |
			| value |
			value := aRun require: (self keptValueOf: field in: aRun).
			value == field
				ifFalse: [ aBlock value: field value: value ]
				ifTrue: [ field isRequired ifTrue: [ aRun require: (self withoutRequired: field) ] ] ]
]

{ #category : 'initialization' }
CELMessage >> setType: aType [

	type := aType
]

{ #category : 'accessing' }
CELMessage >> unknownFields [
	"What the library for Protobuf read but does not know, or nil."

	^ nil
]

{ #category : 'reading' }
CELMessage >> valueOfDeclared: aField in: aRun [

	^ aField valueOf: self in: aRun
]

{ #category : 'reading' }
CELMessage >> withField: aName do: aBlock [

	^ (type fieldNamed: aName) ifNil: [ CELFailure noField: aName in: type ] ifNotNil: aBlock
]

{ #category : 'private' }
CELMessage >> withoutRequired: aField [

	^ CELFailure kind: #invalidArgument message: ('The message "{1}" has no value for its required field "{2}"' format: {
				   type runtimeName.
				   aField name })
]
