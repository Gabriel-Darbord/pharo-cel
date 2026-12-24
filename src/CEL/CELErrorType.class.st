"
I am the type of an expression that has a mistake. I am compatible with all types, so that one mistake is reported once.

```smalltalk
CELType error isError ""true""
```
"
Class {
	#name : 'CELErrorType',
	#superclass : 'CELType',
	#category : 'CEL-Types',
	#package : 'CEL',
	#tag : 'Types'
}

{ #category : 'testing' }
CELErrorType >> isError [

	^ true
]

{ #category : 'estimating' }
CELErrorType >> shapeWith: aHints [

	^ CELUnknownShape hints: aHints
]
