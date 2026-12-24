"
I stand for any type in the signature of a function. I am written with a tilde: `first(list<~T>) -> ~T` answers what is in the list.

```smalltalk
CELType listOf: (CELType parameter: 'T') ""list<~T>""
```
"
Class {
	#name : 'CELTypeParameter',
	#superclass : 'CELType',
	#category : 'CEL-Types',
	#package : 'CEL',
	#tag : 'Types'
}

{ #category : 'testing' }
CELTypeParameter >> accepts: aType [

	^ true
]

{ #category : 'testing' }
CELTypeParameter >> hasTypeParameters [

	^ true
]

{ #category : 'testing' }
CELTypeParameter >> isTypeParameter [

	^ true
]

{ #category : 'printing' }
CELTypeParameter >> printOn: aStream [

	aStream
		<< '~';
		<< name
]

{ #category : 'estimating' }
CELTypeParameter >> shapeWith: aHints [

	^ CELUnknownShape hints: aHints
]

{ #category : 'values' }
CELTypeParameter >> valueOf: anObject named: aName in: aRun [

	^ anObject asCELValueIn: aRun
]
