"
I am the shape of a list. All its elements share one shape, which is large enough for each of them.

```smalltalk
(CELListShape size: (CELRange from: 3 to: 3) elements: CELSingleShape new) equalityCost ""0 to 3""
```
"
Class {
	#name : 'CELListShape',
	#superclass : 'CELShape',
	#instVars : [
		'elements'
	],
	#category : 'CEL-Limits',
	#package : 'CEL',
	#tag : 'Limits'
}

{ #category : 'instance creation' }
CELListShape class >> size: aRange elements: aShape [

	^ (self size: aRange) elements: aShape
]

{ #category : 'accessing' }
CELListShape >> elements [

	^ elements
]

{ #category : 'initialization' }
CELListShape >> elements: aShape [

	elements := aShape
]

{ #category : 'costs' }
CELListShape >> equalityCost [

	^ self zeroTo: elements equalityCost + 1 * size
]

{ #category : 'accessing' }
CELListShape >> keys [
	"A macro with two variables gets the positions."

	^ CELSingleShape new
]

{ #category : 'merging' }
CELListShape >> mergedWith: aShape [

	^ self class size: (size or: aShape size) elements: (elements or: aShape elements)
]

{ #category : 'accessing' }
CELListShape >> onlyVariable [

	^ elements
]

{ #category : 'costs' }
CELListShape >> readingCost [

	^ self zeroTo: elements readingCost + 1 * size
]

{ #category : 'costs' }
CELListShape >> textCost [

	^ CELRange from: 1 to: (elements textCost + 2 * size + 3) largest
]

{ #category : 'costs' }
CELListShape >> weight [

	^ self zeroTo: elements weight + 1 * size
]
