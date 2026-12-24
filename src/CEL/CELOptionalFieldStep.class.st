"
I read a field that may be missing: `a.?b`.
"
Class {
	#name : 'CELOptionalFieldStep',
	#superclass : 'CELFieldStep',
	#category : 'CEL-Evaluation',
	#package : 'CEL',
	#tag : 'Evaluation'
}

{ #category : 'private' }
CELOptionalFieldStep >> read: aValue in: aRun [

	^ aValue celType == CELType optional
		  ifTrue: [ aValue celFieldAt: field in: aRun ]
		  ifFalse: [ aValue celOptionalFieldAt: field in: aRun ]
]
