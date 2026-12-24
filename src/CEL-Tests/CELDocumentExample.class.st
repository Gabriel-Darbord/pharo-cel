"
I am a document in the program of the examples. I declare who my owner is, and the message that deletes me is not declared.

```smalltalk
CELDocumentExample ownedBy: (CELPersonExample named: 'Ada' age: 36)
```
"
Class {
	#name : 'CELDocumentExample',
	#superclass : 'Object',
	#instVars : [
		'owner',
		'title',
		'wasDeleted'
	],
	#category : 'CEL-Tests-Examples',
	#package : 'CEL-Tests',
	#tag : 'Examples'
}

{ #category : 'instance creation' }
CELDocumentExample class >> ownedBy: aPerson [

	^ self new setOwner: aPerson
]

{ #category : 'removing' }
CELDocumentExample >> delete [

	wasDeleted := true
]

{ #category : 'accessing' }
CELDocumentExample >> owner [

	<celField: 'CELPersonExample'>
	^ owner
]

{ #category : 'initialization' }
CELDocumentExample >> setOwner: aPerson [

	owner := aPerson.
	title := 'Notes'.
	wasDeleted := false
]

{ #category : 'accessing' }
CELDocumentExample >> title [

	<celField: 'string'>
	^ title
]

{ #category : 'testing' }
CELDocumentExample >> wasDeleted [

	^ wasDeleted
]
