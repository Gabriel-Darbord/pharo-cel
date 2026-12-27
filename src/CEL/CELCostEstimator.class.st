"
I estimate what a rule costs before it runs. The answer is a range: what a CELRun counts is in it when the rule ends without an error, and when the values of the program are not larger than it promised.

I follow the steps that a CELPlanner makes. My visit methods answer the CELShape of the value, and I keep the cost of each node.

What I do not count: what a rule converts each time that it reads it, where the type says only `dyn` or `google.protobuf.Any`, such as a set, a CELAny, or a list in a message; a regular expression that finds many things and reads the rest of the text again after each of them; and keys with the same hash in a map that becomes a dictionary. All of this is counted while the rule runs, so the limit stops them.

```smalltalk
(CELEnvironment new
	variable: 'roles' type: 'list<string>';
	sizeOf: 'roles' atMost: 10;
	compile: 'roles.exists(r, r == ""editor"")') estimatedCost ""1 to 37.0""
```
"
Class {
	#name : 'CELCostEstimator',
	#superclass : 'CELNodeVisitor',
	#instVars : [
		'hints',
		'scope',
		'costs',
		'cost',
		'nodeCount'
	],
	#category : 'CEL-Limits',
	#package : 'CEL',
	#tag : 'Limits'
}

{ #category : 'instance creation' }
CELCostEstimator class >> sizes: aDictionary [
	"The dictionary gives the largest size of variables, and of what is inside of them, by path."

	^ self new setSizes: aDictionary
]

{ #category : 'private' }
CELCostEstimator >> add: aRangeOrNumber [

	cost := cost + aRangeOrNumber
]

{ #category : 'private' }
CELCostEstimator >> add: aSize turnsDoing: aBlock [
	"Add the cost of a loop. The block answers what the parts of one turn cost."

	| before each |
	before := nodeCount.
	each := aBlock value.
	self add: each + (CELComprehensionStep turnCostFor: nodeCount - before) * aSize
]

{ #category : 'private' }
CELCostEstimator >> addNewMapOf: aSize reading: aRange [
	"The range is what it costs to read all keys once. See CELStep>>#mapWithKeys:values:in:."

	self
		add: aSize;
		add: aRange * (aSize highBit + 1)
]

{ #category : 'private' }
CELCostEstimator >> addSometimes: aBlock [
	"What the block visits runs once or never."

	self add: (self costOfAll: aBlock) orNothing
]

{ #category : 'accessing' }
CELCostEstimator >> cost [

	^ cost
]

{ #category : 'accessing' }
CELCostEstimator >> costOf: aNode [
	"Answer what the node costs each time that it runs, with all that is in it. Answer nil for a node that never runs."

	^ costs at: aNode ifAbsent: [ nil ]
]

{ #category : 'private' }
CELCostEstimator >> costOfAll: aBlock [
	"Answer what the nodes that the block visits cost, and do not count it."

	| before |
	before := cost.
	cost := CELRange exactly: 0.
	aBlock value.
	^ [ cost ] ensure: [ cost := before ]
]

{ #category : 'private' }
CELCostEstimator >> costOfElement: aNode do: aBlock [
	"The transformation runs only for the elements that the filter takes. The block gets its shape, or nil if there is none."

	| transform |
	transform := [ aBlock value: (aNode transform ifNotNil: [ :node | self visit: node ]) ].
	^ self costOfAll: [
			  aNode filter ifNil: transform ifNotNil: [ :filter |
					  self visit: filter.
					  self addSometimes: transform ] ]
]

{ #category : 'estimating' }
CELCostEstimator >> estimate: aNode [
	"Estimate the cost of the rule, with that of handing over its value."

	self add: (self visit: aNode) weight
]

{ #category : 'initialization' }
CELCostEstimator >> initialize [

	super initialize.
	hints := CELSizeHints none.
	scope := CELScope new.
	costs := IdentityDictionary new.
	cost := CELRange exactly: 0.
	nodeCount := 0
]

{ #category : 'private' }
CELCostEstimator >> localShapeOf: aName [

	^ scope at: aName
]

{ #category : 'private' }
CELCostEstimator >> mapOf: aSize keys: aShape values: anotherShape for: aNode [
	"With `transformMapEntry` the transformation answers a map, and its entries are copied."

	aNode givesEntry ifFalse: [ ^ CELMapShape size: aSize keys: aShape elements: anotherShape ].
	self add: (anotherShape keysCost + anotherShape equalityCost * aSize) orNothing.
	^ CELMapShape size: (aSize * anotherShape size) orNothing keys: anotherShape keys elements: anotherShape elements
]

{ #category : 'private' }
CELCostEstimator >> merge: aShapeOrNil with: aShape [

	^ aShapeOrNil ifNil: [ aShape ] ifNotNil: [ aShapeOrNil or: aShape ]
]

{ #category : 'private' }
CELCostEstimator >> setSizes: aDictionary [

	hints := CELSizeHints sizes: aDictionary
]

{ #category : 'private' }
CELCostEstimator >> shapeOfReference: aDeclaration [

	self add: aDeclaration cost.
	^ aDeclaration shapeWith: hints
]

{ #category : 'private' }
CELCostEstimator >> shapesOfArguments: nodes areLazy: aBoolean [
	"A lazy function evaluates its last argument only if it needs it."

	| shapes |
	aBoolean ifFalse: [ ^ nodes collect: [ :each | self visit: each ] as: Array ].
	shapes := nodes allButLast collect: [ :each | self visit: each ] as: OrderedCollection.
	self addSometimes: [ shapes add: (self visit: nodes last) ].
	^ shapes asArray
]

{ #category : 'private' }
CELCostEstimator >> sizeOf: aShape filteredBy: aNode [

	^ aNode filter ifNil: [ aShape size ] ifNotNil: [ aShape size orNothing ]
]

{ #category : 'visiting' }
CELCostEstimator >> visit: aNode [

	| shape own |
	nodeCount := nodeCount + 1.
	own := self costOfAll: [ shape := super visit: aNode ].
	costs at: aNode put: own.
	self add: own.
	^ shape
]

{ #category : 'private' }
CELCostEstimator >> visit: aNode isOptional: aBoolean [
	"An optional element is there without its wrapper."

	| shape |
	shape := self visit: aNode.
	^ aBoolean
		  ifTrue: [ shape contents ]
		  ifFalse: [ shape ]
]

{ #category : 'visiting' }
CELCostEstimator >> visitBind: aNode [
	"The value runs when it is needed for the first time, if ever."

	| shape |
	self addSometimes: [ shape := self visit: aNode value ].
	^ self with: { aNode name } shapes: { shape } do: [ self visit: aNode body ]
]

{ #category : 'visiting' }
CELCostEstimator >> visitBlock: aNode [

	^ scope during: [
			  aNode slotsWithNamesDo: [ :slot :name | self addSometimes: [ scope at: name put: (self visit: slot) ] ].
			  self visit: aNode body ]
]

{ #category : 'visiting' }
CELCostEstimator >> visitCall: aNode [
	"Several overloads can fit if a type is `dyn`. Those that only a running rule knows, such as `int < double`, cost no more than the declared ones."

	| overloads shapes range result |
	overloads := aNode overloads.
	shapes := self
		          shapesOfArguments: (overloads first isMember
				           ifTrue: [ aNode children ]
				           ifFalse: [ aNode arguments ])
		          areLazy: (overloads anySatisfy: [ :each | each isLazy ]).
	overloads do: [ :each |
			range := self merge: range with: (each estimatedCostFor: shapes).
			result := self merge: result with: (each shapeOfResultFor: shapes) ].
	self add: range.
	^ result
]

{ #category : 'visiting' }
CELCostEstimator >> visitCollect: aNode [

	^ self withVariablesOf: aNode do: [ :range |
			  | elements |
			  self add: range size turnsDoing: [ self costOfElement: aNode do: [ :shape | elements := shape ] ].
			  CELListShape size: (self sizeOf: range filteredBy: aNode) elements: (elements ifNil: [ scope last ]) ]
]

{ #category : 'visiting' }
CELCostEstimator >> visitConditional: aNode [

	| trueShape falseShape trueCost falseCost |
	self visit: aNode condition.
	trueCost := self costOfAll: [ trueShape := self visit: aNode trueNode ].
	falseCost := self costOfAll: [ falseShape := self visit: aNode falseNode ].
	self add: (trueCost or: falseCost).
	^ trueShape or: falseShape
]

{ #category : 'visiting' }
CELCostEstimator >> visitExpanded: aNode [

	^ self visit: aNode expansion
]

{ #category : 'visiting' }
CELCostEstimator >> visitIdentifier: aNode [

	(self localShapeOf: aNode name) ifNotNil: [ :shape |
			self add: 1.
			^ shape ].
	^ self shapeOfReference: aNode reference
]

{ #category : 'visiting' }
CELCostEstimator >> visitList: aNode [

	| shape size |
	self add: 10.
	aNode elements withIndexDo: [ :each :index |
		shape := self merge: shape with: (self visit: each isOptional: (aNode isOptionalAt: index)) ].
	size := aNode elements size.
	^ CELListShape size: (CELRange from: size - aNode optionalIndexes size to: size) elements: (shape ifNil: [ CELSingleShape new ])
]

{ #category : 'visiting' }
CELCostEstimator >> visitLiteral: aNode [

	^ CELShape ofLiteral: aNode value
]

{ #category : 'visiting' }
CELCostEstimator >> visitLogic: aNode [
	"The first operand always runs. One that decides ends it."

	self visit: aNode operands first.
	aNode operands allButFirst do: [ :each | self addSometimes: [ self visit: each ] ].
	^ CELSingleShape new
]

{ #category : 'visiting' }
CELCostEstimator >> visitMap: aNode [

	| keys values optional size reading |
	self add: 30.
	reading := CELRange exactly: 0.
	aNode entries do: [ :entry |
			| key |
			key := self visit: entry key.
			reading := reading + key equalityCost.
			keys := self merge: keys with: key.
			values := self merge: values with: (self visit: entry value isOptional: entry isOptional) ].
	size := aNode entries size.
	optional := aNode entries count: [ :entry | entry isOptional ].
	size := CELRange from: size - optional to: size.
	self addNewMapOf: size reading: reading.
	^ CELMapShape size: size keys: (keys ifNil: [ CELSingleShape new ]) elements: (values ifNil: [ CELSingleShape new ])
]

{ #category : 'visiting' }
CELCostEstimator >> visitMapEntries: aNode [

	^ self withVariablesOf: aNode do: [ :range |
			  | value result |
			  self add: range size turnsDoing: [ self costOfElement: aNode do: [ :shape | value := shape ] ].
			  result := self
				            mapOf: (self sizeOf: range filteredBy: aNode)
				            keys: range firstVariable
				            values: value
				            for: aNode.
			  self addNewMapOf: result size reading: result size * result keys equalityCost.
			  result ]
]

{ #category : 'visiting' }
CELCostEstimator >> visitOptionalMap: aNode [

	| shape |
	shape := self visit: aNode target.
	self add: 1.
	self with: { aNode name } shapes: { shape contents } do: [ self addSometimes: [ shape := self visit: aNode body ] ].
	^ aNode isFlat
		  ifTrue: [ shape ]
		  ifFalse: [ CELOptionalShape value: shape ]
]

{ #category : 'visiting' }
CELCostEstimator >> visitPresence: aNode [

	self visit: aNode selection operand.
	self add: 1 + aNode selection field celReadingCost.
	^ CELSingleShape new
]

{ #category : 'visiting' }
CELCostEstimator >> visitQuantifier: aNode [
	"Only `exists_one` always looks at all elements."

	self withVariablesOf: aNode do: [ :range |
			| size |
			size := aNode kind = #existsOne
				        ifTrue: [ range size ]
				        ifFalse: [ (range size min: 1) or: range size ].
			self add: size turnsDoing: [ self costOfAll: [ self visit: aNode condition ] ] ].
	^ CELSingleShape new
]

{ #category : 'visiting' }
CELCostEstimator >> visitSelect: aNode [

	| shape |
	aNode reference ifNotNil: [ :declaration | ^ self shapeOfReference: declaration ].
	shape := self visit: aNode operand.
	self
		add: 1 + aNode field celReadingCost;
		add: (shape costOfReading: aNode field).
	shape := shape fieldNamed: aNode field.
	^ aNode isOptional
		  ifTrue: [ CELOptionalShape value: shape ]
		  ifFalse: [ shape ]
]

{ #category : 'visiting' }
CELCostEstimator >> visitStruct: aNode [
	"The message knows what it does with the values."

	| message names shapes |
	message := aNode reference.
	self add: 40.
	names := aNode entries collect: [ :entry | entry key ].
	shapes := aNode entries collect: [ :entry | self visit: entry value isOptional: entry isOptional ].
	names with: shapes do: [ :name :shape | self add: (message costOfField: name with: shape) ].
	^ message shapeOfFields: names with: shapes
]

{ #category : 'private' }
CELCostEstimator >> with: names shapes: shapes do: aBlock [

	^ scope during: [
			  names with: shapes do: [ :name :shape | scope at: name put: shape ].
			  aBlock value ]
]

{ #category : 'private' }
CELCostEstimator >> withVariablesOf: aNode do: aBlock [
	"Visit the range of the comprehension, and then what the block visits. The block gets the shape of the range."

	| range |
	range := self visit: aNode range.
	self add: range keysCost.
	aNode variables size = 1 ifTrue: [ ^ self with: aNode variables shapes: { range onlyVariable } do: [ aBlock value: range ] ].
	self add: (range size * range keys equalityCost) orNothing.
	^ self
		  with: aNode variables
		  shapes: {
				  range firstVariable.
				  range elements }
		  do: [ aBlock value: range ]
]
