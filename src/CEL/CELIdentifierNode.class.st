"
I am a name that stands alone, such as `user`. My name starts with a dot when the expression says that it is absolute, as in `.user`.

After the types are checked, my reference is the declaration that I stand for.

```smalltalk
(CELParser parse: 'user') name. ""'user'""
```
"
Class {
	#name : 'CELIdentifierNode',
	#superclass : 'CELNode',
	#instVars : [
		'name',
		'reference'
	],
	#category : 'CEL-Tree',
	#package : 'CEL',
	#tag : 'Tree'
}

{ #category : 'visiting' }
CELIdentifierNode >> acceptVisitor: aVisitor [

	^ aVisitor visitIdentifier: self
]

{ #category : 'testing' }
CELIdentifierNode >> isAbsolute [
	"Whether I start with a dot, and so do not stand for a variable of a macro."

	^ name first = $.
]

{ #category : 'accessing' }
CELIdentifierNode >> name [

	^ name
]

{ #category : 'accessing' }
CELIdentifierNode >> name: anObject [

	name := anObject
]

{ #category : 'accessing' }
CELIdentifierNode >> qualifiedName [

	^ name
]

{ #category : 'accessing' }
CELIdentifierNode >> reference [

	^ reference
]

{ #category : 'accessing' }
CELIdentifierNode >> reference: anObject [

	reference := anObject
]

{ #category : 'accessing' }
CELIdentifierNode >> variableName [

	^ self isAbsolute ifFalse: [ name ]
]
