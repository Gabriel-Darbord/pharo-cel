Extension { #name : 'CELExplanation' }

{ #category : '*CEL-Inspector' }
CELExplanation >> inspectionParts: aBuilder [

	<inspectorPresentationOrder: 0 title: 'Why'>
	^ aBuilder newTreeTable
		  beResizable;
		  addColumn: (SpStringTableColumn title: 'Part' evaluated: [ :each | each source ]);
		  addColumn: (SpStringTableColumn title: 'Result' evaluated: [ :each | each resultText ]);
		  roots: { part };
		  children: [ :each | each parts ];
		  expandRoots;
		  yourself
]

{ #category : '*CEL-Inspector' }
CELExplanation >> inspectionText: aBuilder [

	<inspectorPresentationOrder: 10 title: 'Text'>
	^ aBuilder newText
		  text: self text;
		  beNotEditable;
		  yourself
]
