Extension { #name : 'Class' }

{ #category : '*CEL' }
Class >> asCELTypeIn: anEnvironment [
	"Answer the type that rules know the instances by."

	^ anEnvironment objectTypeFor: self
]
