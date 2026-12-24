"
I am the macro `cel.bind(x, value, body)`: I give a name to a value, to use it several times and compute it once.

```smalltalk
(CELEnvironment extended parse: 'cel.bind(x, 1 + 1, x * x)') body ""x * x""
```
"
Class {
	#name : 'CELBindNode',
	#superclass : 'CELMacroNode',
	#instVars : [
		'name',
		'value',
		'body'
	],
	#category : 'CEL-Tree',
	#package : 'CEL',
	#tag : 'Tree'
}

{ #category : 'visiting' }
CELBindNode >> acceptVisitor: aVisitor [

	^ aVisitor visitBind: self
]

{ #category : 'accessing' }
CELBindNode >> body [

	^ body
]

{ #category : 'accessing' }
CELBindNode >> body: anObject [

	body := anObject
]

{ #category : 'accessing' }
CELBindNode >> children [

	^ {
		  value.
		  body }
]

{ #category : 'accessing' }
CELBindNode >> name [

	^ name
]

{ #category : 'accessing' }
CELBindNode >> name: anObject [

	name := anObject
]

{ #category : 'evaluating' }
CELBindNode >> value [

	^ value
]

{ #category : 'accessing' }
CELBindNode >> value: anObject [

	value := anObject
]
