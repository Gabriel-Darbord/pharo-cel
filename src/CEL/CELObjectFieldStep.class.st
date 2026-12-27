"
I read a field of an object of the program, when the types were checked. I know the field already, and look it up only for an object of a subclass that is declared too.

```smalltalk
(CELEnvironment new
	 variable: 'p' type: Class;
	 declare: Class with: [ :type | type field: 'name' type: 'string' ];
	 compile: 'p.name') valueWith: { 'p' -> Object } ""#Object""
```
"
Class {
	#name : 'CELObjectFieldStep',
	#superclass : 'CELFieldStep',
	#instVars : [
		'type',
		'declaredField'
	],
	#category : 'CEL-Evaluation',
	#package : 'CEL',
	#tag : 'Evaluation'
}

{ #category : 'private' }
CELObjectFieldStep >> read: aValue in: aRun [

	^ aValue celType == type
		  ifTrue: [ aValue valueOfDeclared: declaredField in: aRun ]
		  ifFalse: [ super read: aValue in: aRun ]
]

{ #category : 'accessing' }
CELObjectFieldStep >> type: anObjectType [

	type := anObjectType.
	declaredField := anObjectType fieldNamed: field
]
