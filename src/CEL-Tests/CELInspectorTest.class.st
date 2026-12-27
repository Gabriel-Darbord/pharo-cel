"
I test the panes that the inspector shows for a rule, for its environment and for the explanation of its result.
"
Class {
	#name : 'CELInspectorTest',
	#superclass : 'TestCase',
	#category : 'CEL-Tests-Tests',
	#package : 'CEL-Tests',
	#tag : 'Tests'
}

{ #category : 'private' }
CELInspectorTest >> rule [

	^ CELEnvironment extended
		  variable: 'user' type: CELPersonExample;
		  compile: 'user.age >= 18 && user.roles.exists(r, r == "editor")'
]

{ #category : 'tests' }
CELInspectorTest >> testExplanation [

	| explanation tree root |
	explanation := self rule explainWith: { 'user' -> (CELPersonExample named: 'Ada' age: 7) }.
	tree := explanation inspectionParts: SpPresenter new.
	root := tree roots first.
	self assert: (self textsOf: tree in: root) last equals: 'false'.
	self assertCollection: (self textsOf: tree in: (tree children value: root) first) equals: #( 'user.age >= 18' 'false' ).
	self assert: (explanation inspectionText: SpPresenter new) text equals: explanation text
]

{ #category : 'tests' }
CELInspectorTest >> testFieldsOfAMessage [
	"A message can be inside of itself. The tree asks for the fields only when somebody opens it."

	| tree order child |
	tree := (CELEnvironment new
		         schema: CELOrderExample firstEdition;
		         variable: 'order' type: 'shop.Order';
		         yourself) inspectionNames: SpPresenter new.
	order := tree roots detect: [ :each | each name = 'order' ].
	self assertCollection: (self textsOf: tree in: order) equals: #( 'order' 'shop.Order' ).
	child := (tree children value: order) detect: [ :each | each name = 'child' ].
	self assertCollection: (self textsOf: tree in: child) equals: #( 'child' 'shop.Order' ).
	self
		assertCollection: ((tree children value: child) collect: [ :each | each name ])
		hasSameElements: #( 'id' 'limit' 'status' 'card' 'cash' 'lines' 'child' )
]

{ #category : 'tests' }
CELInspectorTest >> testFunctionsOfAnEnvironment [

	| table |
	table := self rule environment inspectionFunctions: SpPresenter new.
	self assertCollection: (table items collect: [ :each | (self textsOf: table in: each) first ]) includesAll: #( 'string.startsWith(string) -> bool' 'CELPersonExample.canEdit(CELDocumentExample) -> bool' )
]

{ #category : 'tests' }
CELInspectorTest >> testNamesOfAnEnvironment [

	| tree user |
	tree := self rule environment inspectionNames: SpPresenter new.
	user := tree roots detect: [ :each | each name = 'user' ].
	self assertCollection: (self textsOf: tree in: user) equals: #( 'user' 'CELPersonExample' ).
	self assertCollection: (self textsOf: tree in: (tree children value: user) first) equals: #( 'age' 'int' )
]

{ #category : 'tests' }
CELInspectorTest >> testTreeOfARule [

	| tree root |
	tree := self rule inspectionTree: SpPresenter new.
	root := tree roots first.
	self assertCollection: (self textsOf: tree in: root) equals: #( 'user.age >= 18 && user.roles.exists(r, r == "editor")' 'bool' '3 or more' ).
	self assertCollection: (self textsOf: tree in: (tree children value: root) first) equals: #( 'user.age >= 18' 'bool' '3 to 3' )
]

{ #category : 'tests' }
CELInspectorTest >> testTreeOfARuleThatWasNotChecked [

	| tree |
	tree := (CELEnvironment new compileUnchecked: 'a > 1') inspectionTree: SpPresenter new.
	self assertCollection: (self textsOf: tree in: tree roots first) equals: #( 'a > 1' 'not checked' 'not known' )
]

{ #category : 'private' }
CELInspectorTest >> textsOf: aTable in: anItem [

	^ aTable columns collect: [ :column | column evaluation value: anItem ]
]
