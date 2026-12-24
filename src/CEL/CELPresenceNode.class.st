"
I am the macro `has(user.name)`: I say whether the field is there.

```smalltalk
(CELEnvironment extended parse: 'has({}.a)') selection ""{}.a""
```
"
Class {
	#name : 'CELPresenceNode',
	#superclass : 'CELMacroNode',
	#instVars : [
		'selection'
	],
	#category : 'CEL-Tree',
	#package : 'CEL',
	#tag : 'Tree'
}

{ #category : 'visiting' }
CELPresenceNode >> acceptVisitor: aVisitor [

	^ aVisitor visitPresence: self
]

{ #category : 'accessing' }
CELPresenceNode >> children [

	^ { selection }
]

{ #category : 'accessing' }
CELPresenceNode >> selection [

	^ selection
]

{ #category : 'accessing' }
CELPresenceNode >> selection: anObject [

	selection := anObject
]
