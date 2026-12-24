"
I tell whether a field is there: `has(a.b)`.
"
Class {
	#name : 'CELPresenceStep',
	#superclass : 'CELFieldStep',
	#category : 'CEL-Evaluation',
	#package : 'CEL',
	#tag : 'Evaluation'
}

{ #category : 'private' }
CELPresenceStep >> read: aValue in: aRun [

	^ aValue celHasFieldAt: field in: aRun
]
