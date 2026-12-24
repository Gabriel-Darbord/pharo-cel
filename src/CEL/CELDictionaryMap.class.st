"
I am a map that reads a dictionary of the program, without a copy. The dictionary must not change while a rule runs.

```smalltalk
(CELDictionaryMap on: { 'a' -> 1 } asDictionary) size ""1""
```
"
Class {
	#name : 'CELDictionaryMap',
	#superclass : 'CELMap',
	#instVars : [
		'dictionary'
	],
	#category : 'CEL-Values',
	#package : 'CEL',
	#tag : 'Values'
}

{ #category : 'instance creation' }
CELDictionaryMap class >> on: aDictionary [

	^ self basicNew setDictionary: aDictionary
]

{ #category : 'converting' }
CELDictionaryMap >> asPharoValueIn: aRun [

	^ dictionary
]

{ #category : 'accessing' }
CELDictionaryMap >> atKey: aKey in: aRun ifAbsent: aBlock [

	^ (dictionary at: aKey ifAbsent: [ ^ aBlock value ]) asCELValueIn: aRun
]

{ #category : 'accessing' }
CELDictionaryMap >> dictionary [

	^ dictionary
]

{ #category : 'enumerating' }
CELDictionaryMap >> keysIn: aRun [

	aRun spend: dictionary size.
	^ dictionary keys asArray collect: [ :key | key asCELValueIn: aRun ]
]

{ #category : 'initialization' }
CELDictionaryMap >> setDictionary: aDictionary [

	dictionary := aDictionary
]

{ #category : 'accessing' }
CELDictionaryMap >> size [

	^ dictionary size
]
