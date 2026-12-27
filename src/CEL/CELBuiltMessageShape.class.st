"
I say what is known about a message of Protobuf that a rule wrote: the shapes of the fields that are in the text of the rule. The other fields have their defaults.

```smalltalk
schema := CELProtobufSchema new.
schema message: 'shop.Order' do: [ :order | order repeated: 'lines' type: 'string' ].
(CELEnvironment new
	schema: schema;
	compile: 'shop.Order{lines: [""a"", ""b""]}.lines.all(line, line != """")') estimatedCost ""51 to 59""
```
"
Class {
	#name : 'CELBuiltMessageShape',
	#superclass : 'CELMessageShape',
	#instVars : [
		'shapes'
	],
	#category : 'CEL-Protobuf',
	#package : 'CEL',
	#tag : 'Protobuf'
}

{ #category : 'instance creation' }
CELBuiltMessageShape class >> type: aType shapes: aDictionary [
	"The dictionary goes from the names of the fields that a rule writes to their shapes."

	^ self new setType: aType shapes: aDictionary
]

{ #category : 'costs' }
CELBuiltMessageShape >> costOfReading: aName [
	"The values are there already."

	^ (type fieldNamed: aName)
		  ifNil: [ super costOfReading: aName ]
		  ifNotNil: [ :field | field kind rereadingCostOf: (self shapeOf: field) ]
]

{ #category : 'initialization' }
CELBuiltMessageShape >> setType: aType shapes: aDictionary [

	type := aType.
	shapes := aDictionary.
	hints := CELSizeHints none
]

{ #category : 'accessing' }
CELBuiltMessageShape >> shapeOf: aField [

	^ shapes at: aField name ifAbsent: [ aField shapeOfDefault ]
]

{ #category : 'accessing' }
CELBuiltMessageShape >> shapes [

	^ shapes
]

{ #category : 'costs' }
CELBuiltMessageShape >> weight [
	"A new object is made, with all that is in it."

	^ shapes inject: (CELRange from: 0 to: shapes size) into: [ :sum :shape | sum + shape weight ]
]
