"
I am the type of a value that can be missing: `int_wrapper` is an `int` or `null`. Messages of Protobuf use me for the numbers and texts that they can leave out.

```smalltalk
CELType fromString: 'google.protobuf.Int64Value'. ""int_wrapper""
```
"
Class {
	#name : 'CELWrapperType',
	#superclass : 'CELType',
	#instVars : [
		'wrapped'
	],
	#category : 'CEL-Types',
	#package : 'CEL',
	#tag : 'Types'
}

{ #category : 'private' }
CELWrapperType class >> standard: messageNames of: aType [

	| type |
	type := self standard: { (aType name , '_wrapper') } , (messageNames collect: [ :message | 'google.protobuf.' , message ]).
	type setWrapped: aType.
	^ type
]

{ #category : 'testing' }
CELWrapperType >> accepts: aType [

	^ aType == Null or: [ wrapped accepts: aType ]
]

{ #category : 'values' }
CELWrapperType >> hasNumbersToConvert [

	^ wrapped == CELType uint or: [ wrapped == CELType double ]
]

{ #category : 'testing' }
CELWrapperType >> isNullable [

	^ true
]

{ #category : 'testing' }
CELWrapperType >> isWrapper [

	^ true
]

{ #category : 'initialization' }
CELWrapperType >> setWrapped: aType [

	wrapped := aType
]

{ #category : 'estimating' }
CELWrapperType >> shapeWith: aHints [

	^ wrapped shapeWith: aHints
]

{ #category : 'converting' }
CELWrapperType >> unwrapped [

	^ wrapped
]

{ #category : 'values' }
CELWrapperType >> valueOf: anObject named: aName in: aRun [

	^ anObject ifNotNil: [ wrapped valueOf: anObject named: aName in: aRun ]
]

{ #category : 'accessing' }
CELWrapperType >> wrapped [

	^ wrapped
]
