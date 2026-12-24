"
I am a part of the tree of a regular expression. I can build the instructions that match me, when I am given the instruction that follows me.

```smalltalk
(CELRegexParser new parse: 'a*') canBeEmpty ""true""
```
"
Class {
	#name : 'CELRegexNode',
	#superclass : 'Object',
	#category : 'CEL-Regex',
	#package : 'CEL',
	#tag : 'Regex'
}

{ #category : 'testing' }
CELRegexNode >> canBeEmpty [
	"Whether I can match the empty text."

	^ self subclassResponsibility
]

{ #category : 'building' }
CELRegexNode >> instructionBefore: anInstruction in: aBuilder [
	"Answer the instruction that matches me and then goes on with the argument."

	^ self subclassResponsibility
]

{ #category : 'building' }
CELRegexNode >> instructionCount [
	"Answer how many instructions #instructionBefore:in: makes, without making them."

	^ self subclassResponsibility
]

{ #category : 'testing' }
CELRegexNode >> isBeginOfText [
	"Whether I can match only at the beginning of the text."

	^ false
]
