"
I add `base64.encode` and `base64.decode`, and `base64.encodeUrl` and `base64.decodeUrl` for the alphabet that is safe in the address of a web page.

```smalltalk
CEL evaluate: 'base64.encode(b""hello"")' ""'aGVsbG8='""
```
"
Class {
	#name : 'CELEncodersLibrary',
	#superclass : 'CELLibrary',
	#category : 'CEL-Library',
	#package : 'CEL',
	#tag : 'Library'
}

{ #category : 'testing' }
CELEncodersLibrary class >> isExtra [

	^ true
]

{ #category : 'functions' }
CELEncodersLibrary >> decode: aString [

	<cel: 'base64.decode(string) -> bytes' cost: #textCost: size: #firstSizeOrLess:>
	^ self decode: aString lastDigits: '+/'
]

{ #category : 'private' }
CELEncodersLibrary >> decode: aString lastDigits: aPair [
	"The signs `=` at the end can be there or not, but not in a wrong number. Ends of lines are skipped: long texts are often cut in lines."

	| text bits count |
	text := self withoutPadding: (aString reject: [ :character | character = Character cr or: [ character = Character lf ] ]).
	text size \\ 4 = 1 ifTrue: [ ^ self wrongText ].
	bits := 0.
	count := 0.
	^ ByteArray streamContents: [ :stream |
			  text do: [ :character |
					  | digit |
					  digit := (self digitOf: character lastDigits: aPair) ifNil: [ ^ self wrongText ].
					  bits := (bits bitAnd: 16rFF) * 64 + digit.
					  count := count + 6.
					  count >= 8 ifTrue: [
							  count := count - 8.
							  stream nextPut: ((bits bitShift: count negated) bitAnd: 16rFF) ] ] ]
]

{ #category : 'functions' }
CELEncodersLibrary >> decodeUrl: aString [

	<cel: 'base64.decodeUrl(string) -> bytes' cost: #textCost: size: #firstSizeOrLess:>
	^ self decode: aString lastDigits: '-_'
]

{ #category : 'private' }
CELEncodersLibrary >> digitOf: aCharacter lastDigits: aPair [

	(aCharacter between: $A and: $Z) ifTrue: [ ^ aCharacter codePoint - $A codePoint ].
	(aCharacter between: $a and: $z) ifTrue: [ ^ aCharacter codePoint - $a codePoint + 26 ].
	(aCharacter between: $0 and: $9) ifTrue: [ ^ aCharacter codePoint - $0 codePoint + 52 ].
	aCharacter = aPair first ifTrue: [ ^ 62 ].
	^ aCharacter = aPair last ifTrue: [ 63 ]
]

{ #category : 'functions' }
CELEncodersLibrary >> encode: aByteArray [

	<cel: 'base64.encode(bytes) -> string' cost: #textCost: size: #encodedSize:>
	^ ZnBase64Encoder new encode: aByteArray
]

{ #category : 'functions' }
CELEncodersLibrary >> encodeUrl: aByteArray [

	<cel: 'base64.encodeUrl(bytes) -> string' cost: #textCost: size: #encodedSize:>
	^ (self encode: aByteArray) collect: [ :character |
			  character = $+
				  ifTrue: [ $- ]
				  ifFalse: [
						  character = $/
							  ifTrue: [ $_ ]
							  ifFalse: [ character ] ] ]
]

{ #category : 'size rules' }
CELEncodersLibrary >> encodedSize: shapes [
	"Three bytes become four characters."

	| size |
	size := shapes first size.
	^ CELRange from: size smallest to: size largest * 2 + 2
]

{ #category : 'private' }
CELEncodersLibrary >> withoutPadding: aString [

	| size |
	aString size \\ 4 = 0 ifFalse: [ ^ aString ].
	size := aString size.
	(aString endsWith: '=') ifTrue: [ size := size - 1 ].
	(aString endsWith: '==') ifTrue: [ size := size - 1 ].
	^ aString first: size
]

{ #category : 'private' }
CELEncodersLibrary >> wrongText [

	^ self invalid: 'The text is no valid Base64'
]
