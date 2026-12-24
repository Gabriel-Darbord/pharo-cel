Extension { #name : 'IdentityDictionary' }

{ #category : '*CEL' }
IdentityDictionary >> asCELValueIn: aRun [
	"The strings of a rule are never identical to my keys, so I need a copy that compares them."

	aRun spend: self size.
	^ (Dictionary newFrom: self associations) asCELValueIn: aRun
]
