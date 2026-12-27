"
I am a message that a rule wrote. All my values are checked and converted already.
```smalltalk
schema := CELProtobufSchema new.
schema message: 'shop.Order' do: [ :order | order optional: 'limit' type: 'int32' ].
rule := CELEnvironment new
	        schema: schema;
	        compile: 'shop.Order{limit: 3}'.
rule valueWith: {  } ""shop.Order{limit: 3}""
```
The program gets a CELRecord for me, or an object of the class that the definition names.
"
Class {
	#name : 'CELBuiltMessage',
	#superclass : 'CELMessage',
	#instVars : [
		'values'
	],
	#category : 'CEL-Protobuf',
	#package : 'CEL',
	#tag : 'Protobuf'
}

{ #category : 'instance creation' }
CELBuiltMessage class >> type: aType values: aDictionary [
	"The dictionary goes from a CELMessageField to the value that is kept for it. A field that is not set is not in it."

	^ self basicNew setType: aType values: aDictionary
]

{ #category : 'converting' }
CELBuiltMessage >> asPharoValueIn: aRun [
	"Answer a new object of the class that the definition names, or a CELRecord."

	aRun spend: values size.
	^ type describedClass ifNil: [ self recordIn: aRun ] ifNotNil: [ :class | self newOf: class in: aRun ]
]

{ #category : 'reading' }
CELBuiltMessage >> isSet: aField by: aRaw in: aRun [

	^ true
]

{ #category : 'reading' }
CELBuiltMessage >> keptValueOf: aField from: aRaw in: aRun [

	^ aRaw
]

{ #category : 'converting' }
CELBuiltMessage >> newOf: aClass in: aRun [

	^ values associations
		  inject: aClass new
		  into: [ :object :each | aRun require: (each key write: (each key kind pharoValueFor: each value in: aRun) into: object) ]
]

{ #category : 'reading' }
CELBuiltMessage >> rawValueOf: aField [

	^ values at: aField ifAbsent: [ aField ]
]

{ #category : 'converting' }
CELBuiltMessage >> recordIn: aRun [

	| fields |
	fields := Dictionary new.
	values keysAndValuesDo: [ :field :value | fields at: field name put: (field kind pharoValueFor: value in: aRun) ].
	^ CELRecord type: type runtimeName fields: fields
]

{ #category : 'initialization' }
CELBuiltMessage >> setType: aType values: aDictionary [

	type := aType.
	values := aDictionary
]
