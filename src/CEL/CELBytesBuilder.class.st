"
I collect bytes while the scanner reads them. A character that is not escaped gives its bytes in UTF-8. My counterpart for strings is CELStringBuilder.

```smalltalk
builder := CELBytesBuilder new.
builder addCharacter: $a.
builder contents ""#[97]""
```
"
Class {
	#name : 'CELBytesBuilder',
	#superclass : 'Object',
	#instVars : [
		'stream'
	],
	#category : 'CEL-Syntax',
	#package : 'CEL',
	#tag : 'Syntax'
}

{ #category : 'adding' }
CELBytesBuilder >> addByte: anInteger [

	stream nextPut: anInteger
]

{ #category : 'adding' }
CELBytesBuilder >> addCharacter: aCharacter [

	aCharacter codePoint < 128
		ifTrue: [ stream nextPut: aCharacter codePoint ]
		ifFalse: [ stream nextPutAll: aCharacter asString utf8Encoded ]
]

{ #category : 'adding' }
CELBytesBuilder >> addCodePoint: anInteger [
	"Answer whether I can hold such a character. CEL has no such escape in bytes."

	^ false
]

{ #category : 'accessing' }
CELBytesBuilder >> contents [

	^ stream contents
]

{ #category : 'initialization' }
CELBytesBuilder >> initialize [

	super initialize.
	stream := ByteArray new writeStream
]
