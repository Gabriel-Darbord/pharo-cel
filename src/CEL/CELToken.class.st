"
I am one word of an expression, with the place where it stands in the text. My kind is one of these symbols:

- `#identifier`: a name. Its text can be a reserved word.
- `#quotedIdentifier`: a name between backticks, which only selects a field. My value is the name without the backticks.
- `#literal`: a number, a string or bytes. My value is what it stands for. A whole number has the kind `#integer` or `#unsigned`, and its limits are not checked yet: only the parser knows whether a minus sign comes before it.
- `#operator`: an operator, a bracket or another sign, and also the words `in`, `true`, `false` and `null`.
- `#end`: the end of the text.

```smalltalk
((CELScanner on: 'age') next) kind ""#identifier""
```
"
Class {
	#name : 'CELToken',
	#superclass : 'Object',
	#instVars : [
		'kind',
		'text',
		'value',
		'start'
	],
	#category : 'CEL-Syntax',
	#package : 'CEL',
	#tag : 'Syntax'
}

{ #category : 'instance creation' }
CELToken class >> kind: aSymbol text: aString value: anObject start: anInteger [

	^ self new
		  setKind: aSymbol
		  text: aString
		  value: anObject
		  start: anInteger
]

{ #category : 'accessing' }
CELToken >> description [
	"What an error says it found."

	kind == #end ifTrue: [ ^ 'the end of the text' ].
	^ (text size > 40
		   ifTrue: [ (text first: 40) , '...' ]
		   ifFalse: [ text ]) surroundedBy: '"'
]

{ #category : 'testing' }
CELToken >> is: aSign [
	"Answer whether I am this operator, bracket, sign or word."

	^ kind == #operator and: [ text = aSign ]
]

{ #category : 'testing' }
CELToken >> isIdentifier [

	^ kind == #identifier
]

{ #category : 'testing' }
CELToken >> isNegatable [
	"Whether a minus sign before me is a part of the number."

	^ kind == #integer or: [ kind == #literal and: [ value isFloat ] ]
]

{ #category : 'accessing' }
CELToken >> kind [

	^ kind
]

{ #category : 'printing' }
CELToken >> printOn: aStream [

	super printOn: aStream.
	aStream
		<< '(';
		<< self description;
		<< ')'
]

{ #category : 'initialization' }
CELToken >> setKind: aSymbol text: aString value: anObject start: anInteger [

	kind := aSymbol.
	text := aString.
	value := anObject.
	start := anInteger
]

{ #category : 'accessing' }
CELToken >> start [

	^ start
]

{ #category : 'accessing' }
CELToken >> stop [

	^ start + text size - 1
]

{ #category : 'accessing' }
CELToken >> text [

	^ text
]

{ #category : 'evaluating' }
CELToken >> value [

	^ value
]
