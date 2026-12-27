"
I add two macros for the extensions of a message of proto2: `proto.getExt(message, package.extension)` reads one, and `proto.hasExt(message, package.extension)` asks whether it is set. The name is the full one, without quotes.
```smalltalk
schema := CELProtobufSchema new.
schema message: 'shop.Order' do: [ :order | order optional: 'id' type: 'string' ].
schema extension: 'gift.note' type: 'string' of: 'shop.Order'.
rule := CELEnvironment extended
	        schema: schema;
	        variable: 'order' type: 'shop.Order';
	        compile: 'proto.hasExt(order, gift.note) ? proto.getExt(order, gift.note) : ""none""'.
rule valueWith: { 'order' -> (CELRecord type: 'shop.Order' fields: { 'gift.note' -> 'Hello' }) }. ""'Hello'""
rule valueWith: { 'order' -> (CELRecord type: 'shop.Order' fields: {  }) } ""'none'""
```
"
Class {
	#name : 'CELProtobufLibrary',
	#superclass : 'CELLibrary',
	#category : 'CEL-Library',
	#package : 'CEL',
	#tag : 'Library'
}

{ #category : 'testing' }
CELProtobufLibrary class >> isExtra [

	^ true
]

{ #category : 'private' }
CELProtobufLibrary >> extensionIn: aCall [
	"The extension is a field of the message. Its name is the whole second argument."

	| extension |
	extension := aCall argument: 2.
	(extension isFieldSelection and: [ extension qualifiedName isNotNil ]) ifFalse: [
			aCall
				signal: 'The macro "' , aCall node function , '" needs the full name of an extension here'
				at: extension
				expected: 'a name such as package.extension' ].
	^ CELSelectNode new
		  position: extension position;
		  operand: (aCall argument: 1);
		  field: extension qualifiedName;
		  yourself
]

{ #category : 'accessing' }
CELProtobufLibrary >> macros [

	^ {
		  (CELMacro function: 'proto.getExt' arguments: 2 expansion: [ :call | call expandedTo: (self extensionIn: call) ]).
		  (CELMacro function: 'proto.hasExt' arguments: 2 expansion: [ :call | call presenceOf: (self extensionIn: call) ]) }
]
