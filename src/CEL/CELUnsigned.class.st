"
I am a `uint` of CEL: an integer from 0 to 18446744073709551615. CEL keeps `1u` and `1` apart: they are equal, but one cannot be added to the other. An Integer of Pharo is always an `int`, so I wrap the ones that are not.

```smalltalk
(CELUnsigned value: 3) value. ""3""
CEL evaluate: '3u + 4u'. ""7""
```

A rule gives back a plain Integer. Make an instance of me to give a `uint` to a variable of the type `dyn`. For a variable declared as `uint`, a plain Integer is enough.
"
Class {
	#name : 'CELUnsigned',
	#superclass : 'Object',
	#instVars : [
		'value'
	],
	#category : 'CEL-Values',
	#package : 'CEL',
	#tag : 'Values'
}

{ #category : 'testing' }
CELUnsigned class >> includes: anInteger [

	^ anInteger between: 0 and: 16rFFFFFFFFFFFFFFFF
]

{ #category : 'accessing' }
CELUnsigned class >> maxValue [

	^ 16rFFFFFFFFFFFFFFFF
]

{ #category : 'instance creation' }
CELUnsigned class >> value: anInteger [

	(self includes: anInteger) ifFalse: [ ^ DomainError signalFrom: 0 to: self maxValue ].
	^ self basicNew setValue: anInteger
]

{ #category : 'comparing' }
CELUnsigned >> = anObject [
	"I am equal to another one of me only. The equality of CEL, where `1u == 1`, is #celEquals:."

	^ self class = anObject class and: [ value = anObject value ]
]

{ #category : 'values' }
CELUnsigned >> asCELValueIn: aRun [

	^ self
]

{ #category : 'converting' }
CELUnsigned >> asInteger [

	^ value
]

{ #category : 'values' }
CELUnsigned >> asPharoValueIn: aRun [

	^ value
]

{ #category : 'values' }
CELUnsigned >> celEquals: aValue in: aRun [

	^ value celEquals: aValue in: aRun
]

{ #category : 'values' }
CELUnsigned >> celIsZero [

	^ value = 0
]

{ #category : 'converting' }
CELUnsigned >> celJSONIn: aRun [

	^ value celJSONIn: aRun
]

{ #category : 'values' }
CELUnsigned >> celKey [

	^ value
]

{ #category : 'values' }
CELUnsigned >> celNumber [

	^ value
]

{ #category : 'printing' }
CELUnsigned >> celPrintOn: aStream [

	aStream
		print: value;
		<< 'u'
]

{ #category : 'values' }
CELUnsigned >> celType [

	^ CELType uint
]

{ #category : 'values' }
CELUnsigned >> celWriteWith: aFormatter [

	aFormatter write: value printString
]

{ #category : 'comparing' }
CELUnsigned >> hash [

	^ value hash
]

{ #category : 'printing' }
CELUnsigned >> printOn: aStream [

	aStream
		print: value;
		<< 'u'
]

{ #category : 'initialization' }
CELUnsigned >> setValue: anInteger [

	value := anInteger
]

{ #category : 'evaluating' }
CELUnsigned >> value [

	^ value
]
