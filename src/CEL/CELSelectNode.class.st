"
I select a field of something, as in `user.age`. I also stand for the dot in a name that has several parts, such as `google.protobuf.Any`: the text does not tell them apart. When the checker finds out that I am such a name, my reference is its declaration.

With `user.?age` I am optional: I give an optional value, which is empty when there is no such field.

```smalltalk
(CELParser parse: 'user.age') field. ""'age'""
```
"
Class {
	#name : 'CELSelectNode',
	#superclass : 'CELNode',
	#instVars : [
		'operand',
		'field',
		'isOptional',
		'reference',
		'qualifiedName'
	],
	#category : 'CEL-Tree',
	#package : 'CEL',
	#tag : 'Tree'
}

{ #category : 'visiting' }
CELSelectNode >> acceptVisitor: aVisitor [

	^ aVisitor visitSelect: self
]

{ #category : 'accessing' }
CELSelectNode >> children [

	^ { operand }
]

{ #category : 'accessing' }
CELSelectNode >> field [

	^ field
]

{ #category : 'accessing' }
CELSelectNode >> field: anObject [

	field := anObject
]

{ #category : 'initialization' }
CELSelectNode >> initialize [

	super initialize.
	isOptional := false
]

{ #category : 'testing' }
CELSelectNode >> isFieldSelection [

	^ isOptional not
]

{ #category : 'accessing' }
CELSelectNode >> isOptional [

	^ isOptional
]

{ #category : 'accessing' }
CELSelectNode >> isOptional: anObject [

	isOptional := anObject
]

{ #category : 'accessing' }
CELSelectNode >> operand [

	^ operand
]

{ #category : 'accessing' }
CELSelectNode >> operand: anObject [

	operand := anObject
]

{ #category : 'accessing' }
CELSelectNode >> precedence [

	^ 8
]

{ #category : 'accessing' }
CELSelectNode >> qualifiedName [
	"I keep my name, because a rule can have one with hundreds of parts, and each part is asked for the name that ends with it."

	isOptional ifTrue: [ ^ nil ].
	^ qualifiedName ifNil: [ qualifiedName := operand qualifiedName ifNotNil: [ :prefix | prefix , '.' , field ] ]
]

{ #category : 'accessing' }
CELSelectNode >> reference [

	^ reference
]

{ #category : 'accessing' }
CELSelectNode >> reference: anObject [

	reference := anObject
]

{ #category : 'testing' }
CELSelectNode >> startsWithDigit [

	^ operand startsWithDigit
]
