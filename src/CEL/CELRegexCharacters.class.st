"
I match one character of my set.
"
Class {
	#name : 'CELRegexCharacters',
	#superclass : 'CELRegexNode',
	#instVars : [
		'set'
	],
	#category : 'CEL-Regex',
	#package : 'CEL',
	#tag : 'Regex'
}

{ #category : 'testing' }
CELRegexCharacters >> canBeEmpty [

	^ false
]

{ #category : 'building' }
CELRegexCharacters >> instructionBefore: anInstruction in: aBuilder [

	^ aBuilder add: (CELRegexCharacterInstruction new
			   set: set;
			   next: anInstruction;
			   yourself)
]

{ #category : 'accessing' }
CELRegexCharacters >> set [

	^ set
]

{ #category : 'accessing' }
CELRegexCharacters >> set: anObject [

	set := anObject
]
