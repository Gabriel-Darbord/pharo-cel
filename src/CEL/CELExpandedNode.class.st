"
I am a macro that only stands for another expression, my expansion.
"
Class {
	#name : 'CELExpandedNode',
	#superclass : 'CELMacroNode',
	#instVars : [
		'expansion'
	],
	#category : 'CEL-Tree',
	#package : 'CEL',
	#tag : 'Tree'
}

{ #category : 'visiting' }
CELExpandedNode >> acceptVisitor: aVisitor [

	^ aVisitor visitExpanded: self
]

{ #category : 'accessing' }
CELExpandedNode >> children [

	^ { expansion }
]

{ #category : 'accessing' }
CELExpandedNode >> expansion [

	^ expansion
]

{ #category : 'accessing' }
CELExpandedNode >> expansion: anObject [

	expansion := anObject
]

{ #category : 'accessing' }
CELExpandedNode >> variableName [

	^ expansion variableName
]
