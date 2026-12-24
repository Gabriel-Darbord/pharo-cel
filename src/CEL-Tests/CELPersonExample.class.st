"
I am an object of a program that has rules. The pragmas of my methods say what a rule can use. My password is not among it.

```smalltalk
(CELPersonExample named: 'Ada' age: 36) fullName
```
"
Class {
	#name : 'CELPersonExample',
	#superclass : 'Object',
	#instVars : [
		'firstName',
		'lastName',
		'age',
		'nickname',
		'roles',
		'manager',
		'password',
		'scores'
	],
	#category : 'CEL-Tests-Examples',
	#package : 'CEL-Tests',
	#tag : 'Examples'
}

{ #category : 'instance creation' }
CELPersonExample class >> named: aString age: anInteger [

	^ self new setFirstName: aString age: anInteger
]

{ #category : 'accessing' }
CELPersonExample >> age [

	<celField: 'int'>
	^ age
]

{ #category : 'accessing' }
CELPersonExample >> age: anObject [

	age := anObject
]

{ #category : 'accessing' }
CELPersonExample >> broken [
	"What goes wrong here is not for the author of a rule."

	<celField: 'int'>
	^ self error: 'The password is ' , password
]

{ #category : 'testing' }
CELPersonExample >> canEdit: aDocument [

	<celMethod: 'canEdit(CELDocumentExample) -> bool'>
	^ aDocument owner == self
]

{ #category : 'accessing' }
CELPersonExample >> fullName [

	<celField: 'name' type: 'string'>
	^ firstName , ' ' , lastName
]

{ #category : 'accessing' }
CELPersonExample >> manager [

	<celField: 'CELPersonExample'>
	^ manager
]

{ #category : 'accessing' }
CELPersonExample >> manager: aPerson [

	manager := aPerson
]

{ #category : 'accessing' }
CELPersonExample >> nickname [

	<celField: 'string'>
	^ nickname
]

{ #category : 'accessing' }
CELPersonExample >> nickname: aString [

	nickname := aString
]

{ #category : 'accessing' }
CELPersonExample >> password [

	^ password
]

{ #category : 'accessing' }
CELPersonExample >> roleAt: anInteger or: aString [

	<celMethod: 'role(int, string) -> string' cost: 3>
	^ roles at: anInteger ifAbsent: [ aString ]
]

{ #category : 'accessing' }
CELPersonExample >> roles [

	<celField: 'list<string>'>
	^ roles
]

{ #category : 'accessing' }
CELPersonExample >> scores [

	<celField: 'map<string, uint>'>
	^ scores
]

{ #category : 'initialization' }
CELPersonExample >> setFirstName: aString age: anInteger [

	firstName := aString.
	lastName := 'Example'.
	age := anInteger.
	roles := OrderedCollection new.
	scores := Dictionary new.
	password := 'secret'
]
