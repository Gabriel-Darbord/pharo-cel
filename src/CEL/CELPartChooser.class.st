"
I choose which parts of an expression explain what it gave. The rule is still running when I do it, so what I leave out takes no memory.

```smalltalk
((CELEnvironment new compile: '1 > 0 && 1 > 3') explainWith: {  }) part parts first source ""'1 > 3'""
```
"
Class {
	#name : 'CELPartChooser',
	#superclass : 'CELNodeVisitor',
	#instVars : [
		'part'
	],
	#category : 'CEL-Explanation',
	#package : 'CEL',
	#tag : 'Explanation'
}

{ #category : 'choosing' }
CELPartChooser >> choosePartsOf: aPart [

	part := aPart.
	self visit: aPart node
]

{ #category : 'private' }
CELPartChooser >> hasValue [

	^ part result isCELValue
]

{ #category : 'private' }
CELPartChooser >> keepErrors [
	"Without a value, only what has no value either explains it."

	part keepParts: (part parts reject: [ :each | each result isCELValue ])
]

{ #category : 'visiting' }
CELPartChooser >> visitConditional: aNode [
	"The condition says why this side was chosen."
]

{ #category : 'visiting' }
CELPartChooser >> visitExpanded: aNode [
	"What a macro stands for is not what the user wrote, but the parts of it are."

	part parts ifNotEmpty: [ :parts | part keepParts: parts last parts ]
]

{ #category : 'visiting' }
CELPartChooser >> visitLogic: aNode [
	"One operand can be enough: a false one of `&&`, a true one of `||`."

	part result == aNode isAnd not
		ifTrue: [ part keepParts: (part parts select: [ :each | each result == part result ]) ]
		ifFalse: [ self visitNode: aNode ]
]

{ #category : 'visiting' }
CELPartChooser >> visitMacro: aNode [
	"The parts of a loop are its list, and then what it did with each element."
]

{ #category : 'visiting' }
CELPartChooser >> visitNode: aNode [
	"All parts explain a value."

	self hasValue ifFalse: [ self keepErrors ]
]

{ #category : 'visiting' }
CELPartChooser >> visitPresence: aNode [

	self hasValue ifFalse: [ self keepErrors ]
]

{ #category : 'visiting' }
CELPartChooser >> visitQuantifier: aNode [
	"One element can be enough: the one where `all` is false, or `exists` is true."

	((aNode kind = #all and: [ part result == false ]) or: [ aNode kind = #exists and: [ part result == true ] ]) ifFalse: [ ^ self ].
	part parts size > 2 ifTrue: [
			part keepParts: {
					part parts first.
					part parts last } ]
]

{ #category : 'visiting' }
CELPartChooser >> visitSelect: aNode [
	"The value of a field says enough, but it must know the object it comes from: the field of a message can be not set. Without a value, that object is a part."

	self hasValue ifFalse: [ ^ self ].
	aNode isOptional ifFalse: [ part parts ifNotEmpty: [ :parts | part origin: parts last result ] ].
	part keepParts: #(  )
]
