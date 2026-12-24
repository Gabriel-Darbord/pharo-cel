Extension { #name : 'CELEnvironment' }

{ #category : '*CEL-Inspector' }
CELEnvironment >> inspectionFunctions: aBuilder [

	<inspectorPresentationOrder: 10 title: 'Functions'>
	^ aBuilder newTable
		  beResizable;
		  addColumn: (SpStringTableColumn title: 'Function' evaluated: [ :each | each printString ]);
		  items: ((self functions flatCollect: [ :each | each overloads ]) select: [ :each | each isDeclared ]) asOrderedCollection;
		  yourself
]

{ #category : '*CEL-Inspector' }
CELEnvironment >> inspectionNames: aBuilder [

	<inspectorPresentationOrder: 0 title: 'Names'>
	^ aBuilder newTreeTable
		  beResizable;
		  addColumn: (SpStringTableColumn title: 'Name' evaluated: [ :each | each name ]);
		  addColumn: (SpStringTableColumn title: 'Type' evaluated: [ :each | each type printString ]);
		  roots: self declarations;
		  children: [ :each | each type fields ];
		  yourself
]
