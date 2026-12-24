"
I write a syntax tree as an expression again. I write parentheses only where they are needed, and one space around the operators with two operands. A macro is written as the call that it was. Comments are lost.

```smalltalk
(CELParser parse: '((a+b))*c ? ""yes"":r""n\o""') printString.
""'(a + b) * c ? """"yes"""" : """"n\\o""""'""
```
"
Class {
	#name : 'CELPrinter',
	#superclass : 'CELNodeVisitor',
	#instVars : [
		'stream'
	],
	#category : 'CEL-Tree',
	#package : 'CEL',
	#tag : 'Tree'
}

{ #category : 'instance creation' }
CELPrinter class >> on: aStream [

	^ self new setStream: aStream
]

{ #category : 'writing' }
CELPrinter class >> writeCharacter: aCharacter on: aStream [
	"Write a character of a text between double quotes."

	| code |
	(aCharacter = $" or: [ aCharacter = $\ ]) ifTrue: [
			^ aStream
				  nextPut: $\;
				  nextPut: aCharacter ].
	code := aCharacter codePoint.
	(code >= 32 and: [ code ~= 127 ]) ifTrue: [ ^ aStream nextPut: aCharacter ].
	code = 9 ifTrue: [ ^ aStream << '\t' ].
	code = 10 ifTrue: [ ^ aStream << '\n' ].
	code = 13 ifTrue: [ ^ aStream << '\r' ].
	aStream << '\x' << (code printPaddedWith: $0 to: 2 base: 16)
]

{ #category : 'initialization' }
CELPrinter >> setStream: aStream [

	stream := aStream
]

{ #category : 'private' }
CELPrinter >> visit: aNode above: aPrecedence [
	"Write the node, between parentheses if it does not bind more strongly than this."

	aNode precedence > aPrecedence ifTrue: [ ^ self visit: aNode ].
	stream nextPut: $(.
	self visit: aNode.
	stream nextPut: $)
]

{ #category : 'private' }
CELPrinter >> visitAll: nodes [

	nodes do: [ :node | self visit: node ] separatedBy: [ stream << ', ' ]
]

{ #category : 'visiting' }
CELPrinter >> visitCall: aNode [

	aNode target ifNotNil: [ :target |
			self visit: target above: 7.
			stream nextPut: $. ].
	stream << aNode function << '('.
	self visitAll: aNode arguments.
	stream nextPut: $)
]

{ #category : 'visiting' }
CELPrinter >> visitConditional: aNode [

	self visit: aNode condition above: 1.
	stream << ' ? '.
	self visit: aNode trueNode above: 1.
	stream << ' : '.
	self visit: aNode falseNode
]

{ #category : 'visiting' }
CELPrinter >> visitIdentifier: aNode [

	stream << aNode name
]

{ #category : 'visiting' }
CELPrinter >> visitIndex: aNode [

	self visit: aNode operand above: 7.
	stream << (aNode isOptional
		 ifTrue: [ '[?' ]
		 ifFalse: [ '[' ]).
	self visit: aNode index.
	stream nextPut: $]
]

{ #category : 'visiting' }
CELPrinter >> visitList: aNode [

	stream nextPut: $[.
	aNode elements doWithIndex: [ :element :index |
			index > 1 ifTrue: [ stream << ', ' ].
			(aNode isOptionalAt: index) ifTrue: [ stream nextPut: $? ].
			self visit: element ].
	stream nextPut: $]
]

{ #category : 'visiting' }
CELPrinter >> visitLiteral: aNode [

	aNode value celPrintOn: stream
]

{ #category : 'visiting' }
CELPrinter >> visitLogic: aNode [

	aNode operands
		do: [ :operand | self visit: operand above: aNode precedence ]
		separatedBy: [ stream << ' ' << aNode operator << ' ' ]
]

{ #category : 'visiting' }
CELPrinter >> visitMacro: aNode [

	self visitCall: aNode call
]

{ #category : 'visiting' }
CELPrinter >> visitMap: aNode [

	self writeEntries: aNode entries keys: [ :key | self visit: key ]
]

{ #category : 'visiting' }
CELPrinter >> visitOperator: aNode [

	aNode isUnary ifTrue: [ ^ self visitUnaryOperator: aNode ].
	self visit: aNode arguments first above: aNode precedence - 1.
	stream << ' ' << aNode operator << ' '.
	self visit: aNode arguments second above: aNode precedence
]

{ #category : 'visiting' }
CELPrinter >> visitSelect: aNode [

	self visit: aNode operand above: 7.
	stream << (aNode isOptional
		 ifTrue: [ '.?' ]
		 ifFalse: [ '.' ]).
	self writeField: aNode field
]

{ #category : 'visiting' }
CELPrinter >> visitStruct: aNode [

	stream << aNode typeName.
	self writeEntries: aNode entries keys: [ :field | self writeField: field ]
]

{ #category : 'private' }
CELPrinter >> visitUnaryOperator: aNode [
	"A minus sign before a number is a part of the number, so the opposite of the number 1 is `-(1)`."

	| operand |
	operand := aNode arguments first.
	stream << aNode operator.
	(aNode function = '-_' and: [ operand startsWithDigit ]) ifFalse: [ ^ self visit: operand above: aNode precedence - 1 ].
	stream nextPut: $(.
	self visit: operand.
	stream nextPut: $)
]

{ #category : 'private' }
CELPrinter >> writeEntries: entries keys: aBlock [

	stream nextPut: ${.
	entries
		do: [ :entry |
				entry isOptional ifTrue: [ stream nextPut: $? ].
				aBlock value: entry key.
				stream << ': '.
				self visit: entry value ]
		separatedBy: [ stream << ', ' ].
	stream nextPut: $}
]

{ #category : 'private' }
CELPrinter >> writeField: aName [

	((aName first isLetter or: [ aName first = $_ ]) and: [
			 (aName allSatisfy: [ :character | character isAlphaNumeric or: [ character = $_ ] ]) and: [
				 (CELScanner keywords includes: aName) not ] ])
		ifTrue: [ stream << aName ]
		ifFalse: [ stream << '`' << aName << '`' ]
]
