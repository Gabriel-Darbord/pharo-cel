"
I am the shape of a map. My elements are its values.

```smalltalk
(CELMapShape size: (CELRange from: 2 to: 2) keys: (CELTextShape size: (CELRange from: 1 to: 5)) elements: CELSingleShape new) keys size ""1 to 5""
```
"
Class {
	#name : 'CELMapShape',
	#superclass : 'CELListShape',
	#instVars : [
		'keys'
	],
	#category : 'CEL-Limits',
	#package : 'CEL',
	#tag : 'Limits'
}

{ #category : 'instance creation' }
CELMapShape class >> size: aRange keys: aShape elements: anotherShape [

	^ (self size: aRange elements: anotherShape) keys: aShape
]

{ #category : 'costs' }
CELMapShape >> equalityCost [

	^ self zeroTo: keys equalityCost * 2 + elements equalityCost + 2 * size
]

{ #category : 'accessing' }
CELMapShape >> keys [

	^ keys
]

{ #category : 'initialization' }
CELMapShape >> keys: aShape [

	keys := aShape
]

{ #category : 'costs' }
CELMapShape >> keysCost [

	^ self zeroTo: size
]

{ #category : 'merging' }
CELMapShape >> mergedWith: aShape [

	^ CELMapShape size: (size or: aShape size) keys: (keys or: aShape keys) elements: (elements or: aShape elements)
]

{ #category : 'accessing' }
CELMapShape >> onlyVariable [

	^ keys
]

{ #category : 'costs' }
CELMapShape >> readingCost [

	^ self zeroTo: keys equalityCost + elements readingCost + 3 * size
]

{ #category : 'costs' }
CELMapShape >> textCost [

	^ CELRange
		  from: 1
		  to: (size highBit + keys equalityCost + (keys textCost * 2) + elements textCost + 4 * size + 3) largest
]

{ #category : 'costs' }
CELMapShape >> weight [

	^ self zeroTo: keys weight + keys equalityCost + elements weight + 1 * size
]
