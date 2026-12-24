"
I am a part of an expression that was read. My subclasses make the syntax tree. I know the place where I start in the text, and how deep the tree under me is. After the types are checked, I also know my type.

I print myself as an expression that can be read again:

```smalltalk
(CELParser parse: '1+2 * x') printString. ""'1 + 2 * x'""
```

To do something for each kind of node, write a subclass of CELNodeVisitor.
"
Class {
	#name : 'CELNode',
	#superclass : 'Object',
	#instVars : [
		'position',
		'depth',
		'type'
	],
	#category : 'CEL-Tree',
	#package : 'CEL',
	#tag : 'Tree'
}

{ #category : 'testing' }
CELNode >> canBeNumber [
	"Whether my value can be a number, as far as one sees without a check of the types."

	^ true
]

{ #category : 'testing' }
CELNode >> canBeNumbers [
	"Whether I can be a list of numbers."

	^ self canBeNumber
]

{ #category : 'accessing' }
CELNode >> children [
	"The nodes under me, in the order in which they stand in the text."

	^ #(  )
]

{ #category : 'accessing' }
CELNode >> depth [
	"How many nodes there are on the longest way from me down to a leaf."

	^ depth ifNil: [ depth := 1 + (self children inject: 0 into: [ :deepest :child | deepest max: child depth ]) ]
]

{ #category : 'explaining' }
CELNode >> explainedStep: aStep [
	"Answer a step that does the same, and tells what came out of it. What a literal gives is what is written there."

	^ self isMadeOfLiterals
		  ifTrue: [ aStep ]
		  ifFalse: [ CELExplainedStep for: self step: aStep ]
]

{ #category : 'testing' }
CELNode >> isFieldSelection [
	"Whether I am written as `something.field`, and so can be tested with `has`."

	^ false
]

{ #category : 'testing' }
CELNode >> isMadeOfLiterals [

	^ false
]

{ #category : 'accessing' }
CELNode >> listElements [
	"The nodes of my elements if I am written as a list, or nil."

	^ nil
]

{ #category : 'testing' }
CELNode >> literalInteger [
	"The integer that I am if I am written as one, or nil."

	^ nil
]

{ #category : 'accessing' }
CELNode >> position [

	^ position
]

{ #category : 'accessing' }
CELNode >> position: anObject [

	position := anObject
]

{ #category : 'accessing' }
CELNode >> precedence [
	"How strongly my operator binds its operands. A node that needs no parentheses anywhere has the highest number."

	^ 9
]

{ #category : 'printing' }
CELNode >> printOn: aStream [

	(CELPrinter on: aStream) visit: self
]

{ #category : 'accessing' }
CELNode >> qualifiedName [
	"The name I am if I am made of names and dots only, such as `google.protobuf.Any`, or nil."

	^ nil
]

{ #category : 'testing' }
CELNode >> startsWithDigit [
	"Whether a minus sign written before me becomes a part of a number."

	^ false
]

{ #category : 'accessing' }
CELNode >> type [

	^ type
]

{ #category : 'accessing' }
CELNode >> type: anObject [

	type := anObject
]

{ #category : 'accessing' }
CELNode >> variableName [
	"The name that I declare as the variable of a macro, or nil if I am not a simple name."

	^ nil
]
