"
I know the local variables at one place of a rule, and what a visitor of the tree keeps for each of them. A variable hides an outer one of the same name.

I find a name in a time that does not grow with the number of names, because a rule from a stranger can have thousands of them.

```smalltalk
| scope |
scope := CELScope new.
scope at: 'x' put: 1.
scope during: [ scope at: 'x' put: 2; at: 'x' ]. ""2""
scope at: 'x' ""1""
```
"
Class {
	#name : 'CELScope',
	#superclass : 'Object',
	#instVars : [
		'values',
		'hidden'
	],
	#category : 'CEL-Tree',
	#package : 'CEL',
	#tag : 'Tree'
}

{ #category : 'accessing' }
CELScope >> at: aName [
	"Answer what belongs to the innermost variable of this name, or nil if there is none."

	^ values at: aName ifAbsent: [ nil ]
]

{ #category : 'accessing' }
CELScope >> at: aName put: anObject [
	"The name stands for this variable until the end of the innermost #during:."

	hidden addLast: aName -> (self at: aName).
	^ values at: aName put: anObject
]

{ #category : 'evaluating' }
CELScope >> during: aBlock [
	"Answer the value of the block. The variables that it declares are forgotten afterwards."

	| count |
	count := hidden size.
	^ aBlock ensure: [ [ hidden size > count ] whileTrue: [ self forgetLast ] ]
]

{ #category : 'private' }
CELScope >> forgetLast [

	| last |
	last := hidden removeLast.
	last value ifNil: [ values removeKey: last key ] ifNotNil: [ :outer | values at: last key put: outer ]
]

{ #category : 'initialization' }
CELScope >> initialize [

	super initialize.
	values := Dictionary new.
	hidden := OrderedCollection new
]

{ #category : 'accessing' }
CELScope >> last [
	"Answer what belongs to the variable that was declared last."

	^ self at: hidden last key
]
