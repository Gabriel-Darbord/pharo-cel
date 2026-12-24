"
I am a type that is not known yet, such as the type of the elements of `[]`. The checker binds me when it learns more.

While the arguments of a call are looked at, the type parameters of its function are such variables too. These become more general when an argument is `dyn`. A variable that belongs to a value keeps what it knows.

```smalltalk
(CELEnvironment new compile: '[]') type ""list<dyn>""
```
"
Class {
	#name : 'CELTypeVariable',
	#superclass : 'CELTypeParameter',
	#instVars : [
		'binding',
		'isOfCall'
	],
	#category : 'CEL-Checking',
	#package : 'CEL',
	#tag : 'Checking'
}

{ #category : 'comparing' }
CELTypeVariable >> = anObject [

	^ self == anObject
]

{ #category : 'accessing' }
CELTypeVariable >> binding [
	"What I stand for, as far as it is known, or nil."

	^ binding
]

{ #category : 'accessing' }
CELTypeVariable >> binding: aType [

	binding := aType
]

{ #category : 'comparing' }
CELTypeVariable >> hash [

	^ self identityHash
]

{ #category : 'accessing' }
CELTypeVariable >> isOfCall [

	^ isOfCall
]

{ #category : 'accessing' }
CELTypeVariable >> isOfCall: aBoolean [

	isOfCall := aBoolean
]

{ #category : 'testing' }
CELTypeVariable >> isTypeVariable [

	^ true
]
