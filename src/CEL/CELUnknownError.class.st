"
I tell a program that a rule needs a value that is not known. My names say which ones.

```smalltalk
[ CEL evaluate: 'x > 1' with: { 'x' -> (CELUnknown named: 'x') } ] on: CELUnknownError do: [ :error | error names ] ""#('x')""
```
"
Class {
	#name : 'CELUnknownError',
	#superclass : 'CELException',
	#instVars : [
		'names'
	],
	#category : 'CEL-Errors',
	#package : 'CEL',
	#tag : 'Errors'
}

{ #category : 'accessing' }
CELUnknownError >> messageText [

	^ 'The rule needs what is not known: ' , (', ' join: names)
]

{ #category : 'accessing' }
CELUnknownError >> names [

	^ names
]

{ #category : 'accessing' }
CELUnknownError >> names: anObject [

	names := anObject
]
