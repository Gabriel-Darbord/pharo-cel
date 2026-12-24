"
I am a value written in the expression: a number, a string, bytes, `true`, `false` or `null`.

```smalltalk
(CELParser parse: '""hello""') value. ""'hello'""
```
"
Class {
	#name : 'CELLiteralNode',
	#superclass : 'CELNode',
	#instVars : [
		'value'
	],
	#category : 'CEL-Tree',
	#package : 'CEL',
	#tag : 'Tree'
}

{ #category : 'visiting' }
CELLiteralNode >> acceptVisitor: aVisitor [

	^ aVisitor visitLiteral: self
]

{ #category : 'testing' }
CELLiteralNode >> canBeNumber [

	^ value celNumber isNotNil
]

{ #category : 'testing' }
CELLiteralNode >> isMadeOfLiterals [

	^ true
]

{ #category : 'testing' }
CELLiteralNode >> literalInteger [

	^ value celType == CELType int ifTrue: [ value ]
]

{ #category : 'testing' }
CELLiteralNode >> startsWithDigit [

	^ value isNumber and: [ self printString first isDigit ]
]

{ #category : 'evaluating' }
CELLiteralNode >> value [

	^ value
]

{ #category : 'accessing' }
CELLiteralNode >> value: anObject [

	value := anObject celLiteral
]
