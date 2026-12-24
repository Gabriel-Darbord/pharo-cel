"
I am the shape of a text or of bytes.

```smalltalk
(CELTextShape size: (CELRange from: 0 to: 50)) equalityCost ""0 to 5.0""
```
"
Class {
	#name : 'CELTextShape',
	#superclass : 'CELShape',
	#category : 'CEL-Limits',
	#package : 'CEL',
	#tag : 'Limits'
}

{ #category : 'accessing' }
CELTextShape >> elements [

	^ CELSingleShape new
]

{ #category : 'costs' }
CELTextShape >> equalityCost [

	^ self zeroTo: size * 0.1
]

{ #category : 'accessing' }
CELTextShape >> keys [

	^ CELSingleShape new
]

{ #category : 'costs' }
CELTextShape >> textCost [
	"One character can become eight hexadecimal digits."

	^ CELRange from: 1 to: (size * 0.8 + 3) largest
]

{ #category : 'costs' }
CELTextShape >> weight [

	^ CELRange exactly: 0
]
