"
I am a visitor of syntax trees. For each kind of node I have a message, and all of them end in #visitNode:, which visits the children. A subclass redefines the messages for the nodes that matter to it. CELPrinter is an example.

```smalltalk
(CELParser parse: '1+1') printString ""'1 + 1'""
```
"
Class {
	#name : 'CELNodeVisitor',
	#superclass : 'Object',
	#category : 'CEL-Tree',
	#package : 'CEL',
	#tag : 'Tree'
}

{ #category : 'visiting' }
CELNodeVisitor >> visit: aNode [

	^ aNode acceptVisitor: self
]

{ #category : 'visiting' }
CELNodeVisitor >> visitBind: aNode [

	^ self visitMacro: aNode
]

{ #category : 'visiting' }
CELNodeVisitor >> visitBlock: aNode [

	^ self visitMacro: aNode
]

{ #category : 'visiting' }
CELNodeVisitor >> visitCall: aNode [

	^ self visitNode: aNode
]

{ #category : 'visiting' }
CELNodeVisitor >> visitCollect: aNode [

	^ self visitMacro: aNode
]

{ #category : 'visiting' }
CELNodeVisitor >> visitConditional: aNode [

	^ self visitNode: aNode
]

{ #category : 'visiting' }
CELNodeVisitor >> visitExpanded: aNode [

	^ self visitMacro: aNode
]

{ #category : 'visiting' }
CELNodeVisitor >> visitIdentifier: aNode [

	^ self visitNode: aNode
]

{ #category : 'visiting' }
CELNodeVisitor >> visitIndex: aNode [

	^ self visitOperator: aNode
]

{ #category : 'visiting' }
CELNodeVisitor >> visitList: aNode [

	^ self visitNode: aNode
]

{ #category : 'visiting' }
CELNodeVisitor >> visitLiteral: aNode [

	^ self visitNode: aNode
]

{ #category : 'visiting' }
CELNodeVisitor >> visitLogic: aNode [

	^ self visitNode: aNode
]

{ #category : 'visiting' }
CELNodeVisitor >> visitMacro: aNode [

	^ self visitNode: aNode
]

{ #category : 'visiting' }
CELNodeVisitor >> visitMap: aNode [

	^ self visitNode: aNode
]

{ #category : 'visiting' }
CELNodeVisitor >> visitMapEntries: aNode [

	^ self visitMacro: aNode
]

{ #category : 'visiting' }
CELNodeVisitor >> visitNode: aNode [

	aNode children do: [ :child | self visit: child ]
]

{ #category : 'visiting' }
CELNodeVisitor >> visitOperator: aNode [

	^ self visitCall: aNode
]

{ #category : 'visiting' }
CELNodeVisitor >> visitOptionalMap: aNode [

	^ self visitMacro: aNode
]

{ #category : 'visiting' }
CELNodeVisitor >> visitPresence: aNode [

	^ self visitMacro: aNode
]

{ #category : 'visiting' }
CELNodeVisitor >> visitQuantifier: aNode [

	^ self visitMacro: aNode
]

{ #category : 'visiting' }
CELNodeVisitor >> visitSelect: aNode [

	^ self visitNode: aNode
]

{ #category : 'visiting' }
CELNodeVisitor >> visitStruct: aNode [

	^ self visitNode: aNode
]
