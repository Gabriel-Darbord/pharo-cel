"
I turn the tree of a rule into the steps that run it. All names are looked up here, so that nothing is looked up while a rule runs, except the values themselves.

```smalltalk
((CELPlanner for: CELEnvironment new) visit: (CELParser parse: '1 + 1')) class ""CELCallStep""
```
"
Class {
	#name : 'CELPlanner',
	#superclass : 'CELNodeVisitor',
	#instVars : [
		'environment',
		'variables',
		'scope',
		'localCount'
	],
	#category : 'CEL-Evaluation',
	#package : 'CEL',
	#tag : 'Evaluation'
}

{ #category : 'instance creation' }
CELPlanner class >> for: anEnvironment [

	^ self new setEnvironment: anEnvironment
]

{ #category : 'visiting - macros' }
CELPlanner >> bind: namesAndValues body: aBody at: aNode [

	| locals indexes body |
	locals := OrderedCollection new.
	indexes := OrderedCollection new.
	namesAndValues pairsDo: [ :name :value |
			| step index |
			step := self with: locals do: [ self visit: value ].
			index := self newLocal.
			indexes add: index.
			locals add: name -> [
					CELLazyStep new
						index: index;
						value: step;
						yourself ] ].
	body := self with: locals do: [ self visit: aBody ].
	^ self
		  place: (CELBindStep new
				   indexes: indexes asArray;
				   body: body;
				   yourself)
		  at: aNode
]

{ #category : 'private' }
CELPlanner >> failure: aFailure at: aNode [
	"What is wrong already now is an error only when the rule comes to it."

	^ self
		  place: (CELConstantStep new
				   value: (aFailure atPosition: aNode position);
				   yourself)
		  at: aNode
]

{ #category : 'private - names' }
CELPlanner >> field: aName of: aStep at: aNode [

	^ self
		  place: (CELFieldStep new
				   operand: aStep;
				   field: aName;
				   yourself)
		  at: aNode
]

{ #category : 'accessing' }
CELPlanner >> globalCount [

	^ variables size
]

{ #category : 'accessing' }
CELPlanner >> indexOfVariable: aVariable [

	^ variables indexOf: aVariable ifAbsent: [
			  variables add: aVariable.
			  variables size ]
]

{ #category : 'private - scope' }
CELPlanner >> local: aName index: anInteger [

	^ aName -> [
		  CELLocalStep new
			  index: anInteger;
			  yourself ]
]

{ #category : 'accessing' }
CELPlanner >> localCount [

	^ localCount
]

{ #category : 'private - scope' }
CELPlanner >> localNamed: aName [
	"Answer a block that makes the step for the innermost local variable, or nil."

	scope reverseDo: [ :each | each key = aName ifTrue: [ ^ each value ] ].
	^ nil
]

{ #category : 'private - scope' }
CELPlanner >> newLocal [

	^ localCount := localCount + 1
]

{ #category : 'private - names' }
CELPlanner >> partsOf: aName [
	"A dot at the beginning stays with the first part."

	^ aName first = $.
		  ifTrue: [
				  | parts |
				  parts := $. split: aName allButFirst.
				  { ('.' , parts first) } , parts allButFirst ]
		  ifFalse: [ $. split: aName ]
]

{ #category : 'private' }
CELPlanner >> place: aStep at: aNode [

	^ aStep
		  position: aNode position;
		  yourself
]

{ #category : 'visiting - macros' }
CELPlanner >> plan: aStep forComprehension: aNode do: aBlock [
	"Evaluate the block while the variables of the comprehension are known."

	| locals |
	aStep range: (self visit: aNode range).
	locals := aNode variables collect: [ :name | self local: name index: self newLocal ].
	aStep firstIndex: localCount - aNode variables size + 1.
	aNode variables size = 2 ifTrue: [ aStep secondIndex: localCount ].
	self with: locals do: aBlock.
	^ self place: aStep at: aNode
]

{ #category : 'visiting - macros' }
CELPlanner >> plan: aStep transformationOf: aNode [

	^ self plan: aStep forComprehension: aNode do: [
			  aNode filter ifNotNil: [ :filter | aStep filter: (self visit: filter) ].
			  aNode transform ifNotNil: [ :transform | aStep transform: (self visit: transform) ] ]
]

{ #category : 'initialization' }
CELPlanner >> setEnvironment: anEnvironment [

	environment := anEnvironment.
	variables := OrderedCollection new.
	scope := OrderedCollection new.
	localCount := 0
]

{ #category : 'planning' }
CELPlanner >> stepClassFor: overloads [
	^ (overloads anySatisfy: [ :each | each isLazy ])
		  ifTrue: [ CELLazyCallStep ]
		  ifFalse: [ CELCallStep ]
]

{ #category : 'private - names' }
CELPlanner >> stepForName: aNode [
	"The node is a name such as `a` or `a.b.c` that the type checker did not look up. Answer nil if it is made of something else than names, or if it begins with a local variable."

	| parts roots steps |
	parts := aNode qualifiedName ifNil: [ ^ nil ].
	parts := self partsOf: parts.
	(self localNamed: parts first) ifNotNil: [ ^ nil ].
	roots := OrderedCollection new.
	steps := OrderedCollection new.
	parts size to: 1 by: -1 do: [ :size |
			(environment declarationsFor: ('.' join: (parts first: size))) do: [ :declaration |
					| root |
					root := self place: (declaration stepIn: self) at: aNode.
					roots add: root.
					steps add: ((parts allButFirst: size) inject: root into: [ :step :field | self field: field of: step at: aNode ]) ] ].
	roots ifEmpty: [ ^ self failure: (self undeclared: aNode qualifiedName) at: aNode ].
	roots size = 1 ifTrue: [ ^ steps first ].
	^ self
		  place: (CELCandidatesStep new
				   roots: roots asArray;
				   steps: steps asArray;
				   yourself)
		  at: aNode
]

{ #category : 'private - names' }
CELPlanner >> undeclared: aName [

	^ CELFailure kind: #undeclaredReference message: ('"{1}" is not declared' format: { aName })
]

{ #category : 'visiting' }
CELPlanner >> visitBind: aNode [

	^ self
		  bind: {
				  aNode name.
				  aNode value }
		  body: aNode body
		  at: aNode
]

{ #category : 'visiting' }
CELPlanner >> visitBlock: aNode [
	"Each slot can use those before it."

	^ self
		  bind: (aNode slots withIndexCollect: [ :slot :index |
					   {
						   ('@index' , (index - 1) printString).
						   slot } ]) flattened
		  body: aNode body
		  at: aNode
]

{ #category : 'visiting' }
CELPlanner >> visitCall: aNode [

	| function arguments overloads |
	arguments := aNode children.
	(aNode target ifNotNil: [ :target | target qualifiedName ]) ifNotNil: [ :prefix |
			function := environment functionFor: prefix , '.' , aNode function.
			function ifNotNil: [ arguments := aNode arguments ] ].
	function ifNil: [ function := environment functionFor: aNode function ].
	function ifNil: [ ^ self failure: (self undeclared: aNode function) at: aNode ].
	overloads := function overloadsForMember: arguments size > aNode arguments size arguments: arguments size.
	^ self
		  place: ((self stepClassFor: overloads) new
				   setName: function name
				   arguments: (arguments collect: [ :each | self visit: each ] as: Array)
				   overloads: overloads)
		  at: aNode
]

{ #category : 'visiting' }
CELPlanner >> visitCollect: aNode [

	^ self plan: CELCollectStep new transformationOf: aNode
]

{ #category : 'visiting' }
CELPlanner >> visitConditional: aNode [

	^ self
		  place: (CELConditionalStep new
				   condition: (self visit: aNode condition);
				   trueStep: (self visit: aNode trueNode);
				   falseStep: (self visit: aNode falseNode);
				   yourself)
		  at: aNode
]

{ #category : 'visiting' }
CELPlanner >> visitExpanded: aNode [

	^ self visit: aNode expansion
]

{ #category : 'visiting' }
CELPlanner >> visitIdentifier: aNode [

	(self localNamed: aNode name) ifNotNil: [ :maker | ^ self place: maker value at: aNode ].
	aNode reference ifNotNil: [ :declaration | ^ self place: (declaration stepIn: self) at: aNode ].
	^ self stepForName: aNode
]

{ #category : 'visiting' }
CELPlanner >> visitList: aNode [

	^ self
		  place: (CELListStep new
				   elements: (aNode elements collect: [ :each | self visit: each ] as: Array);
				   optionalIndexes: aNode optionalIndexes;
				   yourself)
		  at: aNode
]

{ #category : 'visiting' }
CELPlanner >> visitLiteral: aNode [

	^ self
		  place: (CELConstantStep new
				   value: aNode value;
				   yourself)
		  at: aNode
]

{ #category : 'visiting' }
CELPlanner >> visitLogic: aNode [

	^ self
		  place: (CELLogicStep new
				   operands: (aNode operands collect: [ :each | self visit: each ] as: Array);
				   decisive: aNode isAnd not;
				   yourself)
		  at: aNode
]

{ #category : 'visiting' }
CELPlanner >> visitMap: aNode [

	^ self
		  place: (CELMapStep new
				   keys: (aNode entries collect: [ :entry | self visit: entry key ] as: Array);
				   values: (aNode entries collect: [ :entry | self visit: entry value ] as: Array);
				   optionalIndexes: ((1 to: aNode entries size) select: [ :index | (aNode entries at: index) isOptional ]);
				   yourself)
		  at: aNode
]

{ #category : 'visiting' }
CELPlanner >> visitMapEntries: aNode [

	| step |
	step := CELMapEntriesStep new
		        givesEntry: aNode givesEntry;
		        yourself.
	^ self plan: step transformationOf: aNode
]

{ #category : 'visiting' }
CELPlanner >> visitOptionalMap: aNode [

	| step index |
	step := CELOptionalMapStep new.
	step
		target: (self visit: aNode target);
		isFlat: aNode isFlat.
	index := self newLocal.
	step index: index.
	self with: { (self local: aNode name index: index) } do: [ step body: (self visit: aNode body) ].
	^ self place: step at: aNode
]

{ #category : 'visiting' }
CELPlanner >> visitPresence: aNode [

	^ self
		  place: (CELPresenceStep new
				   operand: (self visit: aNode selection operand);
				   field: aNode selection field;
				   yourself)
		  at: aNode
]

{ #category : 'visiting' }
CELPlanner >> visitQuantifier: aNode [

	| step |
	step := aNode kind = #existsOne
		        ifTrue: [ CELCountStep new ]
		        ifFalse: [
				        CELQuantifierStep new
					        decisive: aNode kind = #exists;
					        yourself ].
	^ self plan: step forComprehension: aNode do: [ step condition: (self visit: aNode condition) ]
]

{ #category : 'visiting' }
CELPlanner >> visitSelect: aNode [

	aNode isOptional ifTrue: [
			^ self
				  place: (CELOptionalFieldStep new
						   operand: (self visit: aNode operand);
						   field: aNode field;
						   yourself)
				  at: aNode ].
	aNode reference ifNotNil: [ :declaration | ^ self place: (declaration stepIn: self) at: aNode ].
	aNode type ifNil: [ (self stepForName: aNode) ifNotNil: [ :step | ^ step ] ].
	^ self
		  place: (((aNode operand type ifNil: [ CELType dyn ]) stepForField: aNode field)
				   operand: (self visit: aNode operand);
				   yourself)
		  at: aNode
]

{ #category : 'visiting' }
CELPlanner >> visitStruct: aNode [

	| message entries |
	message := environment messageNamed: aNode typeName.
	message ifNil: [ ^ self failure: (self undeclared: aNode typeName) at: aNode ].
	entries := aNode entries.
	^ self
		  place: (CELMessageStep new
				   message: message;
				   fields: (entries collect: [ :entry | entry key ]);
				   values: (entries collect: [ :entry | self visit: entry value ]);
				   optionalIndexes: ((1 to: entries size) select: [ :index | (entries at: index) isOptional ]);
				   yourself)
		  at: aNode
]

{ #category : 'private - scope' }
CELPlanner >> with: names do: aBlock [
	"Evaluate the block while each name stands for a local variable. Each association gives a name and a block that answers its step."

	scope addAll: names.
	^ [ aBlock value ] ensure: [ scope removeLast: names size ]
]
