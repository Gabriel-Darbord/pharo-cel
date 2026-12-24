"
I am the macro `cel.block([a, b], body)`, which programs that simplify expressions write. My body reads the values of the list with `cel.index(0)` and `cel.index(1)`. Each is computed at most once, when it is needed.

```smalltalk
(CELEnvironment extended parse: 'cel.block([1 + 1], cel.index(0) * cel.index(0))') slots size ""1""
```
"
Class {
	#name : 'CELBlockNode',
	#superclass : 'CELMacroNode',
	#instVars : [
		'slots',
		'body'
	],
	#category : 'CEL-Tree',
	#package : 'CEL',
	#tag : 'Tree'
}

{ #category : 'visiting' }
CELBlockNode >> acceptVisitor: aVisitor [

	^ aVisitor visitBlock: self
]

{ #category : 'accessing' }
CELBlockNode >> body [

	^ body
]

{ #category : 'accessing' }
CELBlockNode >> body: anObject [

	body := anObject
]

{ #category : 'accessing' }
CELBlockNode >> children [

	^ slots , { body }
]

{ #category : 'accessing' }
CELBlockNode >> slots [

	^ slots
]

{ #category : 'accessing' }
CELBlockNode >> slots: anObject [

	slots := anObject
]

{ #category : 'enumerating' }
CELBlockNode >> slotsWithNamesDo: aBlock [
	"The block gets each slot and the name of its variable: `cel.index(0)` stands for `@index0`."

	slots withIndexDo: [ :slot :index | aBlock value: slot value: '@index' , (index - 1) printString ]
]
