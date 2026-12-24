Extension { #name : 'CELNode' }

{ #category : '*CEL-Inspector' }
CELNode >> typeText [

	^ type ifNil: [ 'not checked' ] ifNotNil: [ type printString ]
]
