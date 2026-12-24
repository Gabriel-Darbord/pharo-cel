"
I am `transformMap` or `transformMapEntry`: I make a map.

```smalltalk
(CELEnvironment extended compile: '{""a"": 1}.transformMap(k, v, v + 1)') step class ""CELMapEntriesStep""
```
"
Class {
	#name : 'CELMapEntriesStep',
	#superclass : 'CELComprehensionStep',
	#instVars : [
		'filter',
		'transform',
		'givesEntry'
	],
	#category : 'CEL-Evaluation',
	#package : 'CEL',
	#tag : 'Evaluation'
}

{ #category : 'accessing' }
CELMapEntriesStep >> filter [

	^ filter
]

{ #category : 'accessing' }
CELMapEntriesStep >> filter: anObject [

	filter := anObject
]

{ #category : 'accessing' }
CELMapEntriesStep >> givesEntry [

	^ givesEntry
]

{ #category : 'accessing' }
CELMapEntriesStep >> givesEntry: anObject [

	givesEntry := anObject
]

{ #category : 'accessing' }
CELMapEntriesStep >> transform [

	^ transform
]

{ #category : 'accessing' }
CELMapEntriesStep >> transform: anObject [

	transform := anObject
]

{ #category : 'private' }
CELMapEntriesStep >> valueOver: elements of: aValue in: aRun [
	"With `transformMap` each entry keeps its key. With `transformMapEntry` the transformation answers a map, and all its entries go into the result."

	| keys values |
	keys := OrderedCollection new.
	values := OrderedCollection new.
	1 to: elements size do: [ :index |
			| value |
			self
				bindElement: index
				of: elements
				from: aValue
				in: aRun.
			value := filter ifNil: [ true ] ifNotNil: [ filter valueIn: aRun ].
			value == true
				ifTrue: [
						value := transform valueIn: aRun.
						value isCELValue ifFalse: [ ^ value ].
						givesEntry
							ifFalse: [
									keys add: (aRun localAt: firstIndex).
									values add: value ]
							ifTrue: [
									value celType == CELType map ifFalse: [ ^ self noOverloadOf: 'transformMapEntry' for: { value } ].
									(value keysIn: aRun) do: [ :key |
											keys add: key.
											values add: (aRun require: (value at: key in: aRun ifAbsent: [ CELFailure noSuchKey ])) ] ] ]
				ifFalse: [
						value == false ifFalse: [
								^ value isCELValue
									  ifTrue: [ self noOverloadOf: 'transformMap' for: { value } ]
									  ifFalse: [ value ] ] ] ].
	^ self mapWithKeys: keys asArray values: values asArray in: aRun
]
