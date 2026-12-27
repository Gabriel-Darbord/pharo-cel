"
I say what is known about a message of Protobuf that the program gives: the promises for its fields. A message with lists or texts of which nothing was promised can cost anything to compare.

```smalltalk
schema := CELProtobufSchema new.
schema message: 'shop.Order' do: [ :order | order field: 'id' type: 'string'; field: 'limit' type: 'int32' ].
(CELEnvironment new
	schema: schema;
	variable: 'order' type: 'shop.Order';
	sizeOf: 'order.id' atMost: 20;
	compile: 'order == shop.Order{limit: 3}') estimatedCost ""42 to 44""
```
"
Class {
	#name : 'CELMessageShape',
	#superclass : 'CELObjectShape',
	#category : 'CEL-Protobuf',
	#package : 'CEL',
	#tag : 'Protobuf'
}

{ #category : 'costs' }
CELMessageShape >> costOfReading: aName [
	"Each time that a rule reads the field, its value is converted."

	^ (type fieldNamed: aName) ifNil: [ CELRange exactly: 0 ] ifNotNil: [ :field | field kind readingCostOf: (self shapeOf: field) ]
]

{ #category : 'costs' }
CELMessageShape >> equalityCost [
	"Nothing limits how deep a message can be that has messages of its own type in it."

	| cost |
	type isRecursive ifTrue: [ ^ CELRange any ].
	cost := CELRange exactly: type orderedFields size.
	type orderedFields do: [ :field |
			cost := cost + (field kind equalityCostOf: (self shapeOf: field)).
			cost isLimited ifFalse: [ ^ CELRange any ] ].
	^ self zeroTo: cost
]

{ #category : 'accessing' }
CELMessageShape >> fieldNamed: aName [

	^ (type fieldNamed: aName) ifNil: [ CELUnknownShape new ] ifNotNil: [ :field | self shapeOf: field ]
]

{ #category : 'costs' }
CELMessageShape >> packingCost [
	"Only the fields that must be there are looked for."

	^ type hasRequiredFields
		  ifTrue: [ CELRange any ]
		  ifFalse: [ CELRange exactly: 0 ]
]

{ #category : 'accessing' }
CELMessageShape >> shapeOf: aField [

	^ aField shapeWith: (hints child: aField name)
]

{ #category : 'costs' }
CELMessageShape >> textCost [
	"A message has a text in JSON only. That is rare, so I promise nothing."

	^ CELRange any
]
