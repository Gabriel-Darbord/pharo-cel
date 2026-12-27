"
I am a message that a CELProtobufSchema defines. A field of mine that is not set reads as the message without fields, so a rule can go on to the fields of that.
```smalltalk
schema := CELProtobufSchema new.
schema message: 'shop.Line' do: [ :line | line field: 'count' type: 'int32' ].
schema message: 'shop.Order' do: [ :order | order field: 'first' type: 'shop.Line' ].
rule := CELEnvironment new
	        schema: schema;
	        variable: 'order' type: 'shop.Order';
	        compile: 'has(order.first) || order.first.count == 0'.
rule valueWith: { 'order' -> (CELRecord type: 'shop.Order' fields: {  }) } ""true""
```
"
Class {
	#name : 'CELMessageKind',
	#superclass : 'CELFieldKind',
	#category : 'CEL-Protobuf',
	#package : 'CEL',
	#tag : 'Protobuf'
}

{ #category : 'accessing' }
CELMessageKind >> default [

	^ type emptyMessage
]

{ #category : 'accessing' }
CELMessageKind >> messageTypes [

	^ { type }
]

{ #category : 'converting' }
CELMessageKind >> requireComplete: aValue in: aRun [

	aValue requireCompleteIn: aRun
]

{ #category : 'estimating' }
CELMessageKind >> shapeOfDefault [

	^ CELBuiltMessageShape type: type shapes: Dictionary new
]

{ #category : 'converting' }
CELMessageKind >> valueFromProgram: anObject named: aLabel in: aRun [

	^ type valueOf: anObject named: aLabel in: aRun
]

{ #category : 'converting' }
CELMessageKind >> valueFromRule: aValue named: aLabel in: aRun [

	aValue ifNil: [ ^ self ].
	^ aValue celType == type
		  ifTrue: [ aValue ]
		  ifFalse: [ self mismatch: aValue named: aLabel ]
]
