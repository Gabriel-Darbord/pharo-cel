"
I am the shape of an object of the program. Rules see its declared fields.

```smalltalk
type := CELEnvironment new objectTypeFor: Class.
type field: 'name' type: 'string'.
((type shapeWith: (CELSizeHints sizes: { 'name' -> 50 } asDictionary)) fieldNamed: 'name') size ""0 to 50""
```
"
Class {
	#name : 'CELObjectShape',
	#superclass : 'CELSingleShape',
	#instVars : [
		'type',
		'hints'
	],
	#category : 'CEL-Limits',
	#package : 'CEL',
	#tag : 'Limits'
}

{ #category : 'instance creation' }
CELObjectShape class >> type: aType hints: aHints [

	^ self new setType: aType hints: aHints
]

{ #category : 'costs' }
CELObjectShape >> costOfReading: aName [

	^ (self fieldNamed: aName) readingCost
]

{ #category : 'accessing' }
CELObjectShape >> fieldNamed: aName [

	^ (type typeOfField: aName)
		  ifNil: [ super fieldNamed: aName ]
		  ifNotNil: [ :fieldType | fieldType shapeWith: (hints child: aName) ]
]

{ #category : 'merging' }
CELObjectShape >> mergedWith: aShape [
	"Two objects can have different promises for the same field."

	^ self == aShape
		  ifTrue: [ self ]
		  ifFalse: [ CELEitherShape of: {
					  self.
					  aShape } ]
]

{ #category : 'private' }
CELObjectShape >> setType: aType hints: aHints [

	type := aType.
	hints := aHints
]
