"
I help a macro to read a call: I give its arguments, and the names it declares, and I signal a syntax error at the right place when an argument is not what the macro needs. See CELMacro for an example.
"
Class {
	#name : 'CELMacroCall',
	#superclass : 'Object',
	#instVars : [
		'node',
		'parser'
	],
	#category : 'CEL-Syntax',
	#package : 'CEL',
	#tag : 'Syntax'
}

{ #category : 'instance creation' }
CELMacroCall class >> on: aCallNode parser: aParser [

	^ self new setNode: aCallNode parser: aParser
]

{ #category : 'accessing' }
CELMacroCall >> argument: anInteger [

	^ node arguments at: anInteger
]

{ #category : 'accessing' }
CELMacroCall >> arguments [

	^ node arguments
]

{ #category : 'building' }
CELMacroCall >> comprehension: aClass variables: anInteger [
	"Answer a new node that goes through my target."

	^ (self newNode: aClass)
		  range: node target;
		  variables: (self variables: anInteger);
		  yourself
]

{ #category : 'building' }
CELMacroCall >> expandedTo: aNode [

	aNode position ifNil: [ aNode position: node position ].
	^ (self newNode: CELExpandedNode)
		  expansion: aNode;
		  yourself
]

{ #category : 'building' }
CELMacroCall >> newNode: aMacroNodeClass [

	^ aMacroNodeClass new
		  position: node position;
		  call: node;
		  yourself
]

{ #category : 'accessing' }
CELMacroCall >> node [

	^ node
]

{ #category : 'building' }
CELMacroCall >> presenceOf: aNode [

	aNode isFieldSelection ifFalse: [
		self signal: 'The macro "has" needs a field, as in `has(user.name)`' at: aNode expected: 'the selection of a field' ].
	^ (self newNode: CELPresenceNode)
		  selection: aNode;
		  yourself
]

{ #category : 'initialization' }
CELMacroCall >> setNode: aCallNode parser: aParser [

	node := aCallNode.
	parser := aParser
]

{ #category : 'signalling' }
CELMacroCall >> signal: aProblem at: aNode expected: anExpectation [

	^ parser signal: aProblem at: aNode position expected: anExpectation
]

{ #category : 'accessing' }
CELMacroCall >> target [

	^ node target
]

{ #category : 'accessing' }
CELMacroCall >> variable: anInteger [
	"The name that this argument declares. Only a simple name can do so."

	| argument |
	argument := self argument: anInteger.
	^ argument variableName ifNil: [
		  self signal: 'The macro "' , node function , '" declares a variable here' at: argument expected: 'a simple name' ]
]

{ #category : 'accessing' }
CELMacroCall >> variables: anInteger [
	"The names that the first arguments declare."

	| names |
	names := (1 to: anInteger) collect: [ :index | self variable: index ].
	names asSet size = names size ifFalse: [
		self signal: 'The two variables have the same name' at: (self argument: 2) expected: 'another name' ].
	^ names
]
