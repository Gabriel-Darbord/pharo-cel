"
I compute one part of a rule. I am made once, from a node of the tree, and then used for every evaluation. I answer a value of CEL, a CELFailure or a CELUnknown; I never signal an error for something that the rule did wrong.

```smalltalk
(CEL evaluate: '1 + 1') ""2""
```
"
Class {
	#name : 'CELStep',
	#superclass : 'Object',
	#instVars : [
		'position'
	],
	#category : 'CEL-Evaluation',
	#package : 'CEL',
	#tag : 'Evaluation'
}

{ #category : 'errors' }
CELStep >> failure: aSymbol message: aString [

	^ (CELFailure kind: aSymbol message: aString) atPosition: position
]

{ #category : 'testing' }
CELStep >> isConstant [

	^ false
]

{ #category : 'private' }
CELStep >> mapWithKeys: keys values: values in: aRun [
	"The specification allows booleans, whole numbers and texts as keys, each of them once."

	| reading |
	reading := 0.
	keys do: [ :key |
			(key celKey isNil or: [ key celType == CELType double ]) ifTrue: [
				^ self failure: #unsupportedKey message: ('A map has no keys of the type "{1}"' format: { key celType runtimeName }) ].
			reading := reading + key celReadingCost ].
	aRun spend: keys size + (reading * (keys size highBit + 1)).
	^ CELEntriesMap keys: keys values: values ifRepeated: [ self failure: #repeatedKey message: 'A key is in the map twice' ]
]

{ #category : 'errors' }
CELStep >> noOverloadOf: aName for: values [

	^ (CELFailure noOverloadOf: aName for: (values collect: [ :each | each celType ])) atPosition: position
]

{ #category : 'accessing' }
CELStep >> position [

	^ position
]

{ #category : 'accessing' }
CELStep >> position: anObject [

	position := anObject
]

{ #category : 'private' }
CELStep >> unknownOf: aValue with: anUnknown [
	"All my parts are needed, so I answer every name that is not known. anUnknown is nil at first."

	^ anUnknown ifNil: [ aValue ] ifNotNil: [ anUnknown mergedWith: aValue ]
]

{ #category : 'evaluating' }
CELStep >> valueIn: aRun [

	^ self subclassResponsibility
]
