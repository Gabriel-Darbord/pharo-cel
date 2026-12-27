"
I measure the values of variables, to give their sizes to an environment as if the program had promised them.

```smalltalk
(CELSizeMeter new
	 measure: { 'a' -> #( 'x' 'long' ) } asDictionary;
	 sizes) at: 'a.@items' ""4""
```
"
Class {
	#name : 'CELSizeMeter',
	#superclass : 'Object',
	#instVars : [
		'sizes'
	],
	#category : 'CEL-Tests-Conformance',
	#package : 'CEL-Tests',
	#tag : 'Conformance'
}

{ #category : 'initialization' }
CELSizeMeter >> initialize [

	super initialize.
	sizes := Dictionary new
]

{ #category : 'measuring' }
CELSizeMeter >> measure: aDictionary [

	aDictionary keysAndValuesDo: [ :name :value | self measure: value at: name ]
]

{ #category : 'measuring' }
CELSizeMeter >> measure: aValue at: aPath [
	"A value without a size, such as a number, has the size 1."

	aValue isDictionary ifTrue: [
			self put: aValue size at: aPath.
			^ aValue keysAndValuesDo: [ :key :value |
					  self
						  measure: key at: aPath , '.@keys';
						  measure: value at: aPath , '.@values' ] ].
	(aValue isKindOf: CELRecord) ifTrue: [
		^ aValue fields keysAndValuesDo: [ :field :value | self measure: value at: aPath , '.' , field ] ].
	aValue isCollection ifFalse: [ ^ self put: 1 at: aPath ].
	self put: aValue size at: aPath.
	(aValue isString or: [ aValue isKindOf: ByteArray ]) ifFalse: [ aValue do: [ :each | self measure: each at: aPath , '.@items' ] ]
]

{ #category : 'private' }
CELSizeMeter >> put: anInteger at: aPath [

	sizes at: aPath put: (anInteger max: (sizes at: aPath ifAbsent: [ 0 ]))
]

{ #category : 'accessing' }
CELSizeMeter >> sizes [

	^ sizes
]
