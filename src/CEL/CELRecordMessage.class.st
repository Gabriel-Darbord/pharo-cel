"
I stand for a CELRecord. What is in the record is set, unless it is the default of a field that does not know whether it was set.
```smalltalk
schema := CELProtobufSchema new.
schema message: 'shop.Order' do: [ :order | order optional: 'limit' type: 'int32'; field: 'count' type: 'int32' ].
rule := CELEnvironment new
	        schema: schema;
	        variable: 'order' type: 'shop.Order';
	        compile: '[has(order.limit), has(order.count)]'.
rule valueWith: { 'order' -> (CELRecord type: 'shop.Order' fields: { 'limit' -> 0. 'count' -> 0 }) } ""#(true false)""
```
"
Class {
	#name : 'CELRecordMessage',
	#superclass : 'CELNativeMessage',
	#category : 'CEL-Protobuf',
	#package : 'CEL',
	#tag : 'Protobuf'
}

{ #category : 'reading' }
CELRecordMessage >> objectValueOf: aField [

	^ aField rawFrom: (object at: aField name ifAbsent: [ ^ aField ]) isTested: true
]

{ #category : 'accessing' }
CELRecordMessage >> unknownFields [

	^ self unknownFieldsFrom: object unknownFields
]
