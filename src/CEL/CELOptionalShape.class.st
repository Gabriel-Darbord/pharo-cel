"
I am the shape of an optional value. The value can be there or not.

```smalltalk
(CELOptionalShape value: (CELTextShape size: (CELRange from: 0 to: 5))) contents size ""0 to 5""
```
"
Class {
	#name : 'CELOptionalShape',
	#superclass : 'CELShape',
	#instVars : [
		'value'
	],
	#category : 'CEL-Limits',
	#package : 'CEL',
	#tag : 'Limits'
}

{ #category : 'instance creation' }
CELOptionalShape class >> value: aShape [

	^ self new value: aShape
]

{ #category : 'accessing' }
CELOptionalShape >> contents [

	^ value
]

{ #category : 'costs' }
CELOptionalShape >> costOfReading: aName [

	^ value costOfReading: aName
]

{ #category : 'accessing' }
CELOptionalShape >> elements [

	^ value
]

{ #category : 'costs' }
CELOptionalShape >> equalityCost [

	^ value equalityCost
]

{ #category : 'accessing' }
CELOptionalShape >> fieldNamed: aName [

	^ self class value: (value fieldNamed: aName)
]

{ #category : 'merging' }
CELOptionalShape >> mergedWith: aShape [

	^ self class value: (value or: aShape contents)
]

{ #category : 'costs' }
CELOptionalShape >> readingCost [

	^ value readingCost
]

{ #category : 'accessing' }
CELOptionalShape >> size [
	"The size of what is there, for the functions that only take it out."

	^ value size
]

{ #category : 'costs' }
CELOptionalShape >> textCost [

	^ value textCost
]

{ #category : 'initialization' }
CELOptionalShape >> value: aShape [

	value := aShape
]

{ #category : 'costs' }
CELOptionalShape >> weight [

	^ value weight
]
