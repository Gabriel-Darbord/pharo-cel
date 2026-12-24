"
I go through the elements of a list or the keys of a map, with one variable or with two. With two, the variables are the index and the element, or the key and the value.

```smalltalk
(CELEnvironment extended parse: '[1, 2, 3].all(i, x, i < x)') variables ""#('i' 'x')""
```
"
Class {
	#name : 'CELComprehensionNode',
	#superclass : 'CELMacroNode',
	#instVars : [
		'range',
		'variables'
	],
	#category : 'CEL-Tree',
	#package : 'CEL',
	#tag : 'Tree'
}

{ #category : 'accessing' }
CELComprehensionNode >> bodies [
	"The nodes that see my variables."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
CELComprehensionNode >> children [

	^ { range } , self bodies
]

{ #category : 'accessing' }
CELComprehensionNode >> range [

	^ range
]

{ #category : 'accessing' }
CELComprehensionNode >> range: anObject [

	range := anObject
]

{ #category : 'accessing' }
CELComprehensionNode >> variables [

	^ variables
]

{ #category : 'accessing' }
CELComprehensionNode >> variables: anObject [

	variables := anObject
]
