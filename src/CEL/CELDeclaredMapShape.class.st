"
I am the shape of a map of the program. A rule can read its entries as fields, and the program can promise a size for each of them.

```smalltalk
(((CELType mapFrom: CELType string to: CELType dyn) shapeWith: (CELSizeHints sizes: { 'names' -> 3 } asDictionary)) fieldNamed: 'names') size ""0 to 3""
```
"
Class {
	#name : 'CELDeclaredMapShape',
	#superclass : 'CELMapShape',
	#instVars : [
		'valueType',
		'hints'
	],
	#category : 'CEL-Limits',
	#package : 'CEL',
	#tag : 'Limits'
}

{ #category : 'accessing' }
CELDeclaredMapShape >> fieldNamed: aName [

	^ (hints isAboutField: aName)
		  ifTrue: [ valueType shapeWith: (hints child: aName) ]
		  ifFalse: [ elements ]
]

{ #category : 'initialization' }
CELDeclaredMapShape >> valueType: aType hints: aHints [

	valueType := aType.
	hints := aHints
]
