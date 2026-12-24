Extension { #name : 'CELRule' }

{ #category : '*CEL-Inspector' }
CELRule >> costTextOf: aNode [
	"What the part can cost each time it runs."

	^ node type ifNil: [ 'not known' ] ifNotNil: [ (self estimator costOf: aNode) printString ]
]

{ #category : '*CEL-Inspector' }
CELRule >> inspectionTree: aBuilder [

	<inspectorPresentationOrder: 0 title: 'Tree'>
	^ aBuilder newTreeTable
		  beResizable;
		  addColumn: (SpStringTableColumn title: 'Part' evaluated: [ :each | each printString ]);
		  addColumn: (SpStringTableColumn title: 'Type' evaluated: [ :each | each typeText ]);
		  addColumn: (SpStringTableColumn title: 'Cost' evaluated: [ :each | self costTextOf: each ]);
		  roots: { node };
		  children: [ :each | each children ];
		  expandRoots;
		  yourself
]
