"
I am a range of IP addresses, written as an address and the number of bits that all addresses of the range have in common.

```
(CELIPNetwork fromString: '10.0.0.0/8') includes: (CELIPAddress fromString: '10.1.2.3'). ""true""
```
"
Class {
	#name : 'CELIPNetwork',
	#superclass : 'Object',
	#instVars : [
		'address',
		'prefixLength'
	],
	#category : 'CEL-Library',
	#package : 'CEL',
	#tag : 'Library'
}

{ #category : 'instance creation' }
CELIPNetwork class >> address: anIPAddress prefixLength: anInteger [

	^ self new setAddress: anIPAddress prefixLength: anInteger
]

{ #category : 'instance creation' }
CELIPNetwork class >> fromString: aString [
	"Answer nil if the text is no range."

	| index address length |
	aString size > 50 ifTrue: [ ^ nil ].
	index := aString lastIndexOf: $/.
	index = 0 ifTrue: [ ^ nil ].
	address := (CELIPAddress fromString: (aString first: index - 1)) ifNil: [ ^ nil ].
	length := (CELIPAddressReader wholeNumber: (aString allButFirst: index)) ifNil: [ ^ nil ].
	^ length <= address bitCount ifTrue: [ self address: address prefixLength: length ]
]

{ #category : 'comparing' }
CELIPNetwork >> = anObject [

	^ self class = anObject class and: [ address = anObject address and: [ prefixLength = anObject prefixLength ] ]
]

{ #category : 'accessing' }
CELIPNetwork >> address [

	^ address
]

{ #category : 'values' }
CELIPNetwork >> asCELValueIn: aRun [

	^ self
]

{ #category : 'converting' }
CELIPNetwork >> asString [

	^ address asString , '/' , prefixLength printString
]

{ #category : 'writing' }
CELIPNetwork >> celDescribeWith: aDescriber [

	aDescriber write: self asString
]

{ #category : 'values' }
CELIPNetwork >> celType [

	^ CELNetworkLibrary networkType
]

{ #category : 'comparing' }
CELIPNetwork >> hash [

	^ address hash bitXor: prefixLength
]

{ #category : 'testing' }
CELIPNetwork >> includes: anIPAddress [

	^ address version = anIPAddress version and: [ (anIPAddress first: prefixLength) = self prefix ]
]

{ #category : 'testing' }
CELIPNetwork >> includesNetwork: aNetwork [

	^ prefixLength <= aNetwork prefixLength and: [ self includes: aNetwork address ]
]

{ #category : 'testing' }
CELIPNetwork >> isMask [
	"Whether I am written with my first address."

	^ address = self masked address
]

{ #category : 'converting' }
CELIPNetwork >> masked [
	"The same range, written with its first address."

	^ self class
		  address: (CELIPAddress version: address version number: (self prefix bitShift: address bitCount - prefixLength))
		  prefixLength: prefixLength
]

{ #category : 'accessing' }
CELIPNetwork >> prefix [

	^ address first: prefixLength
]

{ #category : 'accessing' }
CELIPNetwork >> prefixLength [

	^ prefixLength
]

{ #category : 'printing' }
CELIPNetwork >> printOn: aStream [

	super printOn: aStream.
	aStream << '(' << self asString << ')'
]

{ #category : 'initialization' }
CELIPNetwork >> setAddress: anIPAddress prefixLength: anInteger [

	address := anIPAddress.
	prefixLength := anInteger
]
