"
I am the shape of a value of type `dyn`. It can be anything, and of any size that the program does not promise.

```smalltalk
CELUnknownShape new equalityCost ""0 or more""
```
"
Class {
	#name : 'CELUnknownShape',
	#superclass : 'CELShape',
	#instVars : [
		'hints'
	],
	#category : 'CEL-Limits',
	#package : 'CEL',
	#tag : 'Limits'
}

{ #category : 'instance creation' }
CELUnknownShape class >> hints: aHints [

	^ self new hints: aHints
]

{ #category : 'private' }
CELUnknownShape >> asMap [
	"A map costs more than a list or a text of the same size. Answer nil if my size is not known, because then nothing is known."

	^ size isLimited ifTrue: [ CELMapShape size: size keys: self keys elements: self elements ]
]

{ #category : 'private' }
CELUnknownShape >> child: aName [

	^ self class hints: (hints child: aName)
]

{ #category : 'accessing' }
CELUnknownShape >> elements [
	"The elements of a list or the values of a map. The program can use both names."

	^ self child: ((hints isAboutField: '@items')
			   ifTrue: [ '@items' ]
			   ifFalse: [ '@values' ])
]

{ #category : 'costs' }
CELUnknownShape >> equalityCost [

	^ self asMap ifNil: [ CELRange any ] ifNotNil: [ :map | map equalityCost ]
]

{ #category : 'accessing' }
CELUnknownShape >> fieldNamed: aName [

	^ (hints isAboutField: aName)
		  ifTrue: [ self child: aName ]
		  ifFalse: [ self elements ]
]

{ #category : 'initialization' }
CELUnknownShape >> hints: aHints [

	hints := aHints.
	size := aHints size
]

{ #category : 'initialization' }
CELUnknownShape >> initialize [

	super initialize.
	self hints: CELSizeHints none
]

{ #category : 'accessing' }
CELUnknownShape >> keys [

	^ self child: '@keys'
]

{ #category : 'costs' }
CELUnknownShape >> keysCost [

	^ self zeroTo: size
]

{ #category : 'merging' }
CELUnknownShape >> mergedWith: aShape [
	"Two values with promises of their own are like a map of the larger size, or like a number."

	hints path = aShape path ifTrue: [ ^ self ].
	(size isLimited and: [ aShape size isLimited ]) ifFalse: [ ^ self class new ].
	^ CELEitherShape of: {
			  (self asMap or: aShape asMap).
			  CELSingleShape new }
]

{ #category : 'accessing' }
CELUnknownShape >> path [

	^ hints path
]

{ #category : 'costs' }
CELUnknownShape >> textCost [

	^ self asMap ifNil: [ CELRange any ] ifNotNil: [ :map | map textCost max: CELSingleShape new textCost ]
]

{ #category : 'costs' }
CELUnknownShape >> weight [

	^ self asMap ifNil: [ CELRange any ] ifNotNil: [ :map | map weight ]
]
