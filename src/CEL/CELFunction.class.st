"
I am a function of the language: a name and one or more overloads. The operators are functions too, with names such as `_+_`.

```smalltalk
(CELEnvironment new functionFor: 'size') overloads size. ""8""
```
"
Class {
	#name : 'CELFunction',
	#superclass : 'Object',
	#instVars : [
		'name',
		'overloads'
	],
	#category : 'CEL-Types',
	#package : 'CEL',
	#tag : 'Types'
}

{ #category : 'instance creation' }
CELFunction class >> named: aString overloads: aCollection [

	^ self new setName: aString overloads: aCollection
]

{ #category : 'accessing' }
CELFunction >> name [

	^ name
]

{ #category : 'accessing' }
CELFunction >> overloads [

	^ overloads
]

{ #category : 'accessing' }
CELFunction >> overloadsForMember: aBoolean arguments: anInteger [

	^ overloads select: [ :each | each isMember = aBoolean and: [ each parameterTypes size = anInteger ] ]
]

{ #category : 'printing' }
CELFunction >> printOn: aStream [

	overloads do: [ :each | aStream print: each ] separatedBy: [ aStream cr ]
]

{ #category : 'initialization' }
CELFunction >> setName: aString overloads: aCollection [

	name := aString.
	overloads := aCollection asArray
]

{ #category : 'adding' }
CELFunction >> with: anOverload [
	"Answer a function that has this overload too. It takes the place of one with the same signature."

	^ self class named: name overloads: (overloads reject: [ :each | each hasSameSignatureAs: anOverload ]) , { anOverload }
]
