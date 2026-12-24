"
I am the shape of a value without parts: a number, a boolean, a time, a type or null.

```smalltalk
CELSingleShape new size ""1 to 1""
```
"
Class {
	#name : 'CELSingleShape',
	#superclass : 'CELShape',
	#category : 'CEL-Limits',
	#package : 'CEL',
	#tag : 'Limits'
}

{ #category : 'accessing' }
CELSingleShape >> elements [
	"A number has no elements, so what is read from me is an error."

	^ self
]

{ #category : 'costs' }
CELSingleShape >> equalityCost [

	^ CELRange exactly: 0
]

{ #category : 'accessing' }
CELSingleShape >> keys [

	^ self
]

{ #category : 'merging' }
CELSingleShape >> mergedWith: aShape [

	^ CELSingleShape new
]

{ #category : 'costs' }
CELSingleShape >> textCost [
	"The longest number is a double of 309 digits with a precision of 100."

	^ CELRange from: 1 to: 45
]

{ #category : 'costs' }
CELSingleShape >> weight [

	^ CELRange exactly: 0
]
