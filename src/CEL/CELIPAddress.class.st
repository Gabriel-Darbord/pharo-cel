"
I am an IP address of version 4 or 6. I am one number of 32 or 128 bits.

```
(CELIPAddress fromString: '2001:DB8:0:0:0:0:0:1') asString. ""'2001:db8::1'""
```

An address with a zone, such as `fe80::1%en0`, and one of version 4 that is written as version 6, such as `::ffff:10.0.0.1`, are refused: the same address must not have two forms.
"
Class {
	#name : 'CELIPAddress',
	#superclass : 'Object',
	#instVars : [
		'version',
		'number'
	],
	#category : 'CEL-Library',
	#package : 'CEL',
	#tag : 'Library'
}

{ #category : 'instance creation' }
CELIPAddress class >> fromString: aString [
	"Answer nil if the text is no address."

	| number |
	(aString includes: $:) ifFalse: [
		^ (CELIPAddressReader numberOfVersion4: aString) ifNotNil: [ :found | self version: 4 number: found ] ].
	number := (CELIPAddressReader numberOfVersion6: aString) ifNil: [ ^ nil ].
	^ (number bitShift: -32) = 16rFFFF
		  ifTrue: [ nil ]
		  ifFalse: [ self version: 6 number: number ]
]

{ #category : 'instance creation' }
CELIPAddress class >> version: aVersion number: anInteger [

	^ self new setVersion: aVersion number: anInteger
]

{ #category : 'comparing' }
CELIPAddress >> = anObject [

	^ self class = anObject class and: [ version = anObject version and: [ number = anObject number ] ]
]

{ #category : 'values' }
CELIPAddress >> asCELValueIn: aRun [

	^ self
]

{ #category : 'converting' }
CELIPAddress >> asString [
	"The form of RFC 5952: letters are small, and two colons stand for the longest row of zeros."

	^ String streamContents: [ :stream |
			  version = 4
				  ifTrue: [ self writeVersion4On: stream ]
				  ifFalse: [ self writeVersion6On: stream ] ]
]

{ #category : 'accessing' }
CELIPAddress >> bitCount [

	^ version = 4
		  ifTrue: [ 32 ]
		  ifFalse: [ 128 ]
]

{ #category : 'writing' }
CELIPAddress >> celDescribeWith: aDescriber [

	aDescriber write: self asString
]

{ #category : 'values' }
CELIPAddress >> celType [

	^ CELNetworkLibrary addressType
]

{ #category : 'accessing' }
CELIPAddress >> first: anInteger [
	"Answer the number that my first bits are."

	^ number bitShift: anInteger - self bitCount
]

{ #category : 'accessing' }
CELIPAddress >> groups [

	^ (112 to: 0 by: -16) collect: [ :shift | (number bitShift: shift negated) bitAnd: 16rFFFF ]
]

{ #category : 'comparing' }
CELIPAddress >> hash [

	^ number hash bitXor: version
]

{ #category : 'testing' }
CELIPAddress >> isBroadcast [

	^ version = 4 and: [ number = 16rFFFFFFFF ]
]

{ #category : 'testing' }
CELIPAddress >> isGlobalUnicast [
	"Private addresses are such ones too."

	^ (self isUnspecified or: [ self isLoopback or: [ self isMulticast or: [ self isLinkLocalUnicast or: [ self isBroadcast ] ] ] ])
		  not
]

{ #category : 'testing' }
CELIPAddress >> isLinkLocalMulticast [

	^ version = 4
		  ifTrue: [ (self first: 24) = 16rE00000 ]
		  ifFalse: [ ((self first: 16) bitAnd: 16rFF0F) = 16rFF02 ]
]

{ #category : 'testing' }
CELIPAddress >> isLinkLocalUnicast [

	^ version = 4
		  ifTrue: [ (self first: 16) = 16rA9FE ]
		  ifFalse: [ (self first: 10) = 2r1111111010 ]
]

{ #category : 'testing' }
CELIPAddress >> isLoopback [

	^ version = 4
		  ifTrue: [ (self first: 8) = 127 ]
		  ifFalse: [ number = 1 ]
]

{ #category : 'testing' }
CELIPAddress >> isMulticast [

	^ version = 4
		  ifTrue: [ (self first: 4) = 14 ]
		  ifFalse: [ (self first: 8) = 16rFF ]
]

{ #category : 'testing' }
CELIPAddress >> isUnspecified [

	^ number = 0
]

{ #category : 'printing' }
CELIPAddress >> longestRowOfZerosIn: numbers [
	"Answer the interval of its indexes. The first one of the longest counts."

	| longest start |
	longest := 1 to: 0.
	start := 1.
	numbers withIndexDo: [ :each :index |
			each = 0
				ifTrue: [ index - start + 1 > longest size ifTrue: [ longest := start to: index ] ]
				ifFalse: [ start := index + 1 ] ].
	^ longest
]

{ #category : 'accessing' }
CELIPAddress >> number [

	^ number
]

{ #category : 'printing' }
CELIPAddress >> printOn: aStream [

	super printOn: aStream.
	aStream << '(' << self asString << ')'
]

{ #category : 'initialization' }
CELIPAddress >> setVersion: aVersion number: anInteger [

	version := aVersion.
	number := anInteger
]

{ #category : 'accessing' }
CELIPAddress >> version [

	^ version
]

{ #category : 'printing' }
CELIPAddress >> writeGroups: numbers on: aStream [

	numbers do: [ :each | aStream << (each printStringBase: 16) asLowercase ] separatedBy: [ aStream << ':' ]
]

{ #category : 'printing' }
CELIPAddress >> writeVersion4On: aStream [

	#( 24 16 8 0 ) do: [ :shift | aStream print: ((number bitShift: shift negated) bitAnd: 255) ] separatedBy: [ aStream << '.' ]
]

{ #category : 'printing' }
CELIPAddress >> writeVersion6On: aStream [

	| groups gap |
	groups := self groups.
	gap := self longestRowOfZerosIn: groups.
	gap size < 2 ifTrue: [ ^ self writeGroups: groups on: aStream ].
	self writeGroups: (groups first: gap first - 1) on: aStream.
	aStream << '::'.
	self writeGroups: (groups allButFirst: gap last) on: aStream
]
