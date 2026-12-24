"
I turn bytes into a text, and refuse bytes that no correct UTF-8 encoder writes.

```smalltalk
CELUTF8 decode: #[ 99 97 102 195 169 ]. ""a String of 4 characters""
CELUTF8 decode: #[ 255 ] ""nil""
```
"
Class {
	#name : 'CELUTF8',
	#superclass : 'Object',
	#category : 'CEL-Values',
	#package : 'CEL',
	#tag : 'Values'
}

{ #category : 'converting' }
CELUTF8 class >> decode: aByteArray [
	"Answer nil if the bytes are not UTF-8."

	| stream |
	stream := aByteArray readStream.
	^ String new: aByteArray size streamContents: [ :text |
			  [ stream atEnd ] whileFalse: [
					  | byte |
					  byte := stream next.
					  text nextPut: (byte < 128
							   ifTrue: [ Character value: byte ]
							   ifFalse: [ (self readCharacter: byte from: stream) ifNil: [ ^ nil ] ]) ] ]
]

{ #category : 'decoding' }
CELUTF8 class >> decodeReplacing: aByteArray [
	"One replacement character stands for all bytes in a row that are not UTF-8."

	| stream isAfterReplacement |
	stream := aByteArray readStream.
	isAfterReplacement := false.
	^ String new: aByteArray size streamContents: [ :text |
			  [ stream atEnd ] whileFalse: [
					  | byte start character |
					  byte := stream next.
					  start := stream position.
					  character := byte < 128
						               ifTrue: [ Character value: byte ]
						               ifFalse: [ self readCharacter: byte from: stream ].
					  character
						  ifNil: [
								  stream position: start.
								  isAfterReplacement ifFalse: [ text nextPut: (Character value: 16rFFFD) ] ]
						  ifNotNil: [ text nextPut: character ].
					  isAfterReplacement := character isNil ] ]
]

{ #category : 'private' }
CELUTF8 class >> read: anInteger bytesAfter: aStart from: aStream minimum: aMinimum [

	| code |
	code := aStart.
	anInteger timesRepeat: [
			| byte |
			byte := aStream next ifNil: [ ^ nil ].
			(byte between: 16r80 and: 16rBF) ifFalse: [ ^ nil ].
			code := code * 64 + byte - 16r80 ].
	(code < aMinimum or: [ code > 16r10FFFF or: [ code between: 16rD800 and: 16rDFFF ] ]) ifTrue: [ ^ nil ].
	^ Character value: code
]

{ #category : 'private' }
CELUTF8 class >> readCharacter: aByte from: aStream [
	"The first byte says how many follow. A character must be written with as few bytes as possible, and the codes from D800 to DFFF are no characters."

	aByte < 16rC2 ifTrue: [ ^ nil ].
	aByte < 16rE0 ifTrue: [
			^ self
				  read: 1
				  bytesAfter: aByte - 16rC0
				  from: aStream
				  minimum: 16r80 ].
	aByte < 16rF0 ifTrue: [
			^ self
				  read: 2
				  bytesAfter: aByte - 16rE0
				  from: aStream
				  minimum: 16r800 ].
	aByte < 16rF5 ifTrue: [
			^ self
				  read: 3
				  bytesAfter: aByte - 16rF0
				  from: aStream
				  minimum: 16r10000 ].
	^ nil
]
