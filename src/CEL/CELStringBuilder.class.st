"
I collect the characters of a string while the scanner reads it. My counterpart for bytes is CELBytesBuilder.

```smalltalk
builder := CELStringBuilder new.
builder addCodePoint: 97.
builder contents ""'a'""
```
"
Class {
	#name : 'CELStringBuilder',
	#superclass : 'Object',
	#instVars : [
		'stream'
	],
	#category : 'CEL-Syntax',
	#package : 'CEL',
	#tag : 'Syntax'
}

{ #category : 'adding' }
CELStringBuilder >> addByte: anInteger [
	"In a string, an escape such as \xFF is the character with this number."

	stream nextPut: (Character value: anInteger)
]

{ #category : 'adding' }
CELStringBuilder >> addCharacter: aCharacter [

	stream nextPut: aCharacter
]

{ #category : 'adding' }
CELStringBuilder >> addCodePoint: anInteger [
	"Answer whether I can hold such a character."

	stream nextPut: (Character value: anInteger).
	^ true
]

{ #category : 'accessing' }
CELStringBuilder >> contents [

	^ stream contents
]

{ #category : 'initialization' }
CELStringBuilder >> initialize [

	super initialize.
	stream := String new writeStream
]
