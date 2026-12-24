"
I read the text of an IP address. I answer nil when it is something else, because a program often asks only whether it is one.

```
CELIPAddressReader numberOfVersion4: '127.0.0.1'. ""2130706433""
CELIPAddressReader numberOfVersion6: '::1'. ""1""
```
"
Class {
	#name : 'CELIPAddressReader',
	#superclass : 'Object',
	#category : 'CEL-Library',
	#package : 'CEL',
	#tag : 'Library'
}

{ #category : 'reading' }
CELIPAddressReader class >> groupsIn: aString isLast: aBoolean [
	"Answer the numbers of 16 bits between the colons, or nil. The last two can be written as an address of version 4."

	| parts groups |
	aString ifEmpty: [ ^ #(  ) ].
	parts := $: split: aString.
	groups := OrderedCollection new.
	parts withIndexDo: [ :part :index |
			((part includes: $.) and: [ aBoolean and: [ index = parts size ] ])
				ifTrue: [
						| number |
						number := (self numberOfVersion4: part) ifNil: [ ^ nil ].
						groups
							add: number // 65536;
							add: number \\ 65536 ]
				ifFalse: [ groups add: ((self hexadecimalGroup: part) ifNil: [ ^ nil ]) ] ].
	^ groups asArray
]

{ #category : 'reading' }
CELIPAddressReader class >> hexadecimalGroup: aString [

	(aString size between: 1 and: 4) ifFalse: [ ^ nil ].
	^ aString asUppercase inject: 0 into: [ :sum :character |
			  | digit |
			  digit := '0123456789ABCDEF' indexOf: character.
			  digit = 0 ifTrue: [ ^ nil ].
			  sum * 16 + digit - 1 ]
]

{ #category : 'reading' }
CELIPAddressReader class >> numberOfGroups: numbers [

	^ numbers inject: 0 into: [ :sum :group | sum * 65536 + group ]
]

{ #category : 'reading' }
CELIPAddressReader class >> numberOfVersion4: aString [
	"A part has no zeros before its first digit, because some programs read those as an octal number."

	| parts number |
	aString size > 15 ifTrue: [ ^ nil ].
	parts := $. split: aString.
	parts size = 4 ifFalse: [ ^ nil ].
	number := 0.
	parts do: [ :part |
			| byte |
			byte := (self wholeNumber: part) ifNil: [ ^ nil ].
			byte > 255 ifTrue: [ ^ nil ].
			number := number * 256 + byte ].
	^ number
]

{ #category : 'reading' }
CELIPAddressReader class >> numberOfVersion6: aString [
	"Two colons stand for as many groups of zeros as are missing, once and for at least one group."

	| gap before after |
	aString size > 45 ifTrue: [ ^ nil ].
	gap := aString findString: '::'.
	gap = 0 ifTrue: [
			before := (self groupsIn: aString isLast: true) ifNil: [ ^ nil ].
			^ before size = 8 ifTrue: [ self numberOfGroups: before ] ].
	before := (self groupsIn: (aString first: gap - 1) isLast: false) ifNil: [ ^ nil ].
	after := (self groupsIn: (aString allButFirst: gap + 1) isLast: true) ifNil: [ ^ nil ].
	before size + after size > 7 ifTrue: [ ^ nil ].
	^ self numberOfGroups: before , (Array new: 8 - before size - after size withAll: 0) , after
]

{ #category : 'reading' }
CELIPAddressReader class >> wholeNumber: aString [
	"Answer nil if this is not a number of one to three digits."

	((aString size between: 1 and: 3) and: [ aString allSatisfy: [ :each | each between: $0 and: $9 ] ]) ifFalse: [ ^ nil ].
	(aString size > 1 and: [ aString first = $0 ]) ifTrue: [ ^ nil ].
	^ aString asInteger
]
