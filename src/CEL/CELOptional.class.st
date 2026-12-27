"
I am an optional value of CEL: there is a value in me, or not.

```smalltalk
(CELOptional with: 3) valueIfNone: [ 0 ]. ""3""
CELOptional none isPresent. ""false""
```
"
Class {
	#name : 'CELOptional',
	#superclass : 'Object',
	#instVars : [
		'value',
		'isPresent'
	],
	#category : 'CEL-Values',
	#package : 'CEL',
	#tag : 'Values'
}

{ #category : 'instance creation' }
CELOptional class >> none [

	^ self basicNew setValue: nil present: false
]

{ #category : 'instance creation' }
CELOptional class >> with: anObject [

	^ self basicNew setValue: anObject present: true
]

{ #category : 'comparing' }
CELOptional >> = anObject [

	self class = anObject class ifFalse: [ ^ false ].
	^ isPresent
		  ifTrue: [ anObject ifPresent: [ :other | value = other ] ifNone: [ false ] ]
		  ifFalse: [ anObject isPresent not ]
]

{ #category : 'converting' }
CELOptional >> asCELValueIn: aRun [

	^ isPresent
		  ifTrue: [ self class with: (value asCELValueIn: aRun) ]
		  ifFalse: [ self ]
]

{ #category : 'converting' }
CELOptional >> asPharoValueIn: aRun [

	^ isPresent
		  ifTrue: [ self class with: (value asPharoValueIn: aRun) ]
		  ifFalse: [ self ]
]

{ #category : 'writing' }
CELOptional >> celDescribeWith: aDescriber [

	self
		ifPresent: [ :present |
				aDescriber write: 'optional.of('.
				aDescriber describe: present.
				aDescriber write: ')' ]
		ifNone: [ aDescriber write: 'optional.none()' ]
]

{ #category : 'values' }
CELOptional >> celEquals: anObject in: aRun [

	anObject celType == self celType ifFalse: [ ^ false ].
	^ isPresent
		  ifTrue: [ anObject ifPresent: [ :other | value celEquals: other in: aRun ] ifNone: [ false ] ]
		  ifFalse: [ anObject isPresent not ]
]

{ #category : 'values' }
CELOptional >> celFieldAt: aName in: aRun [
	"The field of a value that is not there is not there."

	isPresent ifFalse: [ ^ self ].
	^ value celOptionalFieldAt: aName in: aRun
]

{ #category : 'values' }
CELOptional >> celHasFieldAt: aName in: aRun [

	^ isPresent and: [ value celHasFieldAt: aName in: aRun ]
]

{ #category : 'converting' }
CELOptional >> celJSONIn: aRun [
	"I am my value. JSON has nothing for a value that is not there: `null` is a value."

	^ self
		  ifPresent: [ :present | present celJSONIn: aRun ]
		  ifNone: [ CELFailure kind: #typeMismatch message: 'An optional value that is not there has no form in JSON' ]
]

{ #category : 'values' }
CELOptional >> celType [

	^ CELType optional
]

{ #category : 'comparing' }
CELOptional >> hash [

	^ value hash bitXor: isPresent hash
]

{ #category : 'accessing' }
CELOptional >> ifPresent: aBlock ifNone: anotherBlock [

	^ isPresent
		  ifTrue: [ aBlock value: value ]
		  ifFalse: anotherBlock
]

{ #category : 'testing' }
CELOptional >> isPresent [

	^ isPresent
]

{ #category : 'printing' }
CELOptional >> printOn: aStream [

	super printOn: aStream.
	aStream << '('.
	isPresent ifTrue: [ aStream print: value ].
	aStream << ')'
]

{ #category : 'initialization' }
CELOptional >> setValue: anObject present: aBoolean [

	value := anObject.
	isPresent := aBoolean
]

{ #category : 'accessing' }
CELOptional >> valueIfNone: aBlock [

	^ isPresent
		  ifTrue: [ value ]
		  ifFalse: aBlock
]
