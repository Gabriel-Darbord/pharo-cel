"
I know the sizes that the program promises for one of its values, and for what is inside of it. They are given by path: `user.roles` for a field, and `user.roles.@items` for the elements of a list; `@keys` and `@values` for those of a map.

```smalltalk
(((CELSizeHints sizes: { 'user.roles' -> 10 } asDictionary) child: 'user') child: 'roles') size ""0 to 10""
```
"
Class {
	#name : 'CELSizeHints',
	#superclass : 'Object',
	#instVars : [
		'path',
		'sizes'
	],
	#category : 'CEL-Limits',
	#package : 'CEL',
	#tag : 'Limits'
}

{ #category : 'instance creation' }
CELSizeHints class >> none [
	"Nothing was promised."

	^ self sizes: Dictionary new
]

{ #category : 'instance creation' }
CELSizeHints class >> path: aString sizes: aDictionary [

	^ self new setPath: aString sizes: aDictionary
]

{ #category : 'instance creation' }
CELSizeHints class >> sizes: aDictionary [

	^ self path: '' sizes: aDictionary
]

{ #category : 'accessing' }
CELSizeHints >> child: aName [

	^ self class
		  path: (path
				   ifEmpty: [ aName ]
				   ifNotEmpty: [ path , '.' , aName ])
		  sizes: sizes
]

{ #category : 'testing' }
CELSizeHints >> isAboutField: aName [
	"Whether the program said something of the field, or of what is inside of it."

	| fieldPath |
	fieldPath := (self child: aName) path.
	^ sizes keys anySatisfy: [ :each | each = fieldPath or: [ each beginsWith: fieldPath , '.' ] ]
]

{ #category : 'accessing' }
CELSizeHints >> path [

	^ path
]

{ #category : 'private' }
CELSizeHints >> setPath: aString sizes: aDictionary [

	path := aString.
	sizes := aDictionary
]

{ #category : 'accessing' }
CELSizeHints >> size [
	"Without a promise the size can be anything."

	^ sizes at: path ifPresent: [ :size | CELRange from: 0 to: size ] ifAbsent: [ CELRange any ]
]
