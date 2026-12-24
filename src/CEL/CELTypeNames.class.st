"
I find the type for a name in a signature that the program wrote, such as `list<Person>`. A class whose methods have the pragmas for rules is declared when its name is used. A name in a rule never comes to me.

```smalltalk
CELSignatureReader readType: 'timestamp' ""timestamp""
```
"
Class {
	#name : 'CELTypeNames',
	#superclass : 'Object',
	#instVars : [
		'environment',
		'types'
	],
	#category : 'CEL-Objects',
	#package : 'CEL',
	#tag : 'Objects'
}

{ #category : 'instance creation' }
CELTypeNames class >> environment: anEnvironment types: aDictionary [

	^ self new setEnvironment: anEnvironment types: aDictionary
]

{ #category : 'accessing' }
CELTypeNames >> at: aName ifAbsent: aBlock [

	^ types
		  at: aName
		  ifAbsent: [ (self declaredClassNamed: aName) ifNil: aBlock ifNotNil: [ :class | environment objectTypeFor: class ] ]
]

{ #category : 'private' }
CELTypeNames >> declaredClassNamed: aName [
	"Answer the class if its methods have pragmas for rules, or nil."

	| class |
	class := self class environment classNamed: aName.
	(class isNil or: [ CELObjectType isDeclaredBy: class ]) ifTrue: [ ^ class ].
	^ nil
]

{ #category : 'initialization' }
CELTypeNames >> setEnvironment: anEnvironment types: aDictionary [

	environment := anEnvironment.
	types := aDictionary
]
