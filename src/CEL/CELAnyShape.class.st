"
I am the shape of a value whose type is `google.protobuf.Any`. The program gives a message for it, which has to be converted, and nobody knows how large it is.

```smalltalk
(CELType any shapeWith: CELSizeHints none) readingCost. ""0 or more""
(CELType dyn shapeWith: CELSizeHints none) readingCost ""0 to 0""
```
"
Class {
	#name : 'CELAnyShape',
	#superclass : 'CELUnknownShape',
	#category : 'CEL-Protobuf',
	#package : 'CEL',
	#tag : 'Protobuf'
}

{ #category : 'private' }
CELAnyShape >> child: aName [
	"What is inside of the message is converted with it."

	^ CELUnknownShape hints: (hints child: aName)
]

{ #category : 'costs' }
CELAnyShape >> readingCost [

	^ self zeroTo: self textCost
]
