"
I am the shape of a value that is one of several different things, such as an element of `[1, ""a""]`.

```smalltalk
(CELSingleShape new or: (CELTextShape size: (CELRange from: 0 to: 50))) equalityCost ""0 to 5.0""
```
"
Class {
	#name : 'CELEitherShape',
	#superclass : 'CELShape',
	#instVars : [
		'shapes'
	],
	#category : 'CEL-Limits',
	#package : 'CEL',
	#tag : 'Limits'
}

{ #category : 'instance creation' }
CELEitherShape class >> of: aCollection [

	^ self new setShapes: aCollection
]

{ #category : 'merging' }
CELEitherShape >> addedTo: anEitherShape [

	^ anEitherShape mergedWith: self
]

{ #category : 'accessing' }
CELEitherShape >> contents [

	^ self most: [ :shape | shape contents ]
]

{ #category : 'costs' }
CELEitherShape >> costOfReading: aName [

	^ self most: [ :shape | shape costOfReading: aName ]
]

{ #category : 'accessing' }
CELEitherShape >> elements [

	^ self most: [ :shape | shape elements ]
]

{ #category : 'costs' }
CELEitherShape >> equalityCost [

	^ self most: [ :shape | shape equalityCost ]
]

{ #category : 'accessing' }
CELEitherShape >> fieldNamed: aName [

	^ self most: [ :shape | shape fieldNamed: aName ]
]

{ #category : 'accessing' }
CELEitherShape >> keys [

	^ self most: [ :shape | shape keys ]
]

{ #category : 'costs' }
CELEitherShape >> keysCost [

	^ self most: [ :shape | shape keysCost ]
]

{ #category : 'merging' }
CELEitherShape >> mergedWith: aShape [

	^ aShape shapes inject: self into: [ :either :shape | either with: shape ]
]

{ #category : 'private' }
CELEitherShape >> most: aBlock [
	"Answer a range that is right for each of my shapes."

	^ (shapes allButFirst: 1) inject: (aBlock value: shapes first) into: [ :range :shape | range or: (aBlock value: shape) ]
]

{ #category : 'accessing' }
CELEitherShape >> onlyVariable [

	^ self most: [ :shape | shape onlyVariable ]
]

{ #category : 'merging' }
CELEitherShape >> or: aShape [

	^ aShape addedTo: self
]

{ #category : 'merging' }
CELEitherShape >> orDifferent: aShape [

	^ self with: aShape
]

{ #category : 'costs' }
CELEitherShape >> packingCost [

	^ self most: [ :shape | shape packingCost ]
]

{ #category : 'costs' }
CELEitherShape >> readingCost [

	^ self most: [ :shape | shape readingCost ]
]

{ #category : 'private' }
CELEitherShape >> setShapes: aCollection [

	shapes := aCollection.
	size := self most: [ :shape | shape size ]
]

{ #category : 'accessing' }
CELEitherShape >> shapes [

	^ shapes
]

{ #category : 'costs' }
CELEitherShape >> textCost [

	^ self most: [ :shape | shape textCost ]
]

{ #category : 'costs' }
CELEitherShape >> weight [

	^ self most: [ :shape | shape weight ]
]

{ #category : 'merging' }
CELEitherShape >> with: aShape [
	"A shape of a class that I have already is merged with the one that I have."

	| index |
	index := shapes findFirst: [ :each | each class = aShape class ].
	index = 0 ifTrue: [ ^ self class of: shapes , { aShape } ].
	^ self class of: (shapes copy
			   at: index put: ((shapes at: index) or: aShape);
			   yourself)
]
