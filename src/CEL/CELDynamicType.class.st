"
I am a type that says nothing about its values: `dyn` or `any`. The type checker lets an operation on me pass, and the operation looks at its arguments when it runs.

```smalltalk
CELType dyn accepts: CELType int ""true""
```
"
Class {
	#name : 'CELDynamicType',
	#superclass : 'CELType',
	#category : 'CEL-Types',
	#package : 'CEL',
	#tag : 'Types'
}

{ #category : 'testing' }
CELDynamicType >> accepts: aType [

	^ true
]

{ #category : 'testing' }
CELDynamicType >> isDyn [

	^ true
]

{ #category : 'testing' }
CELDynamicType >> isNullable [

	^ true
]

{ #category : 'estimating' }
CELDynamicType >> shapeWith: aHints [

	^ (self == CELType any
		   ifTrue: [ CELAnyShape ]
		   ifFalse: [ CELUnknownShape ]) hints: aHints
]

{ #category : 'values' }
CELDynamicType >> valueOf: anObject named: aName in: aRun [

	^ anObject asCELValueIn: aRun
]
