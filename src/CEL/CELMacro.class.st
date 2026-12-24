"
I rewrite calls that look like me before their arguments mean anything. My expansion is a block that gets a CELMacroCall and answers a node.

I am for a function (`has(a.b)`), for a member (`list.all(x, x > 0)`) or for a function in a namespace (`cel.bind(x, 1, x + x)`). My argument count tells me apart from another macro with the same name.

```smalltalk
| twice |
twice := CELMacro function: 'twice' arguments: 1 expansion: [ :call |
	         call expandedTo: (CELOperatorNode new
			          function: '_+_';
			          arguments: { call argument: 1. call argument: 1 };
			          yourself) ].
(CELParser new
	 macros: { twice };
	 parse: 'twice(x)') expansion printString. ""'x + x'""
```
"
Class {
	#name : 'CELMacro',
	#superclass : 'Object',
	#instVars : [
		'name',
		'namespace',
		'isMember',
		'argumentCount',
		'expansion'
	],
	#category : 'CEL-Syntax',
	#package : 'CEL',
	#tag : 'Syntax'
}

{ #category : 'instance creation' }
CELMacro class >> function: aName arguments: anInteger expansion: aBlock [
	"The number of arguments is nil if it can be any."

	| index |
	index := aName lastIndexOf: $..
	^ self new
		  setName: (aName allButFirst: index)
		  namespace: (index > 1 ifTrue: [ aName first: index - 1 ])
		  arguments: anInteger
		  expansion: aBlock
]

{ #category : 'instance creation' }
CELMacro class >> member: aName arguments: anInteger expansion: aBlock [

	^ (self new
		   setName: aName
		   namespace: nil
		   arguments: anInteger
		   expansion: aBlock) beMember
]

{ #category : 'private - macros' }
CELMacro class >> quantifier: aName kind: aSymbol [

	^ self member: aName arguments: 2 expansion: [ :call |
			  (call comprehension: CELQuantifierNode variables: 1)
				  kind: aSymbol;
				  condition: (call argument: 2) ]
]

{ #category : 'macros' }
CELMacro class >> standard [
	"The macros that the specification asks of every implementation."

	^ {
		  (self function: 'has' arguments: 1 expansion: [ :call | call presenceOf: (call argument: 1) ]).
		  (self quantifier: 'all' kind: #all).
		  (self quantifier: 'exists' kind: #exists).
		  (self quantifier: 'exists_one' kind: #existsOne).
		  (self quantifier: 'existsOne' kind: #existsOne).
		  (self
			   member: 'map'
			   arguments: 2
			   expansion: [ :call | (call comprehension: CELCollectNode variables: 1) transform: (call argument: 2) ]).
		  (self member: 'map' arguments: 3 expansion: [ :call |
				   (call comprehension: CELCollectNode variables: 1)
					   filter: (call argument: 2);
					   transform: (call argument: 3) ]).
		  (self
			   member: 'filter'
			   arguments: 2
			   expansion: [ :call | (call comprehension: CELCollectNode variables: 1) filter: (call argument: 2) ]) }
]

{ #category : 'accessing' }
CELMacro >> argumentCount [

	^ argumentCount
]

{ #category : 'initialization' }
CELMacro >> beMember [

	isMember := true
]

{ #category : 'expanding' }
CELMacro >> expand: aCall in: aParser [

	^ expansion value: (CELMacroCall on: aCall parser: aParser)
]

{ #category : 'testing' }
CELMacro >> hasSameSignatureAs: aMacro [

	^ name = aMacro name and: [
		  namespace = aMacro namespace and: [ isMember = aMacro isMember and: [ argumentCount = aMacro argumentCount ] ] ]
]

{ #category : 'testing' }
CELMacro >> isMember [

	^ isMember
]

{ #category : 'testing' }
CELMacro >> matches: aCall [

	(aCall function = name and: [ argumentCount isNil or: [ argumentCount = aCall arguments size ] ]) ifFalse: [ ^ false ].
	isMember ifTrue: [ ^ aCall target isNotNil ].
	^ (aCall target ifNotNil: [ :target | target qualifiedName ]) = namespace and: [ aCall target isNil = namespace isNil ]
]

{ #category : 'accessing' }
CELMacro >> name [

	^ name
]

{ #category : 'accessing' }
CELMacro >> namespace [

	^ namespace
]

{ #category : 'printing' }
CELMacro >> printOn: aStream [

	super printOn: aStream.
	aStream << '('.
	namespace ifNotNil: [ aStream << namespace << '.' ].
	aStream << name << ')'
]

{ #category : 'initialization' }
CELMacro >> setName: aString namespace: aNamespace arguments: anInteger expansion: aBlock [

	name := aString.
	namespace := aNamespace.
	argumentCount := anInteger.
	expansion := aBlock.
	isMember := false
]
