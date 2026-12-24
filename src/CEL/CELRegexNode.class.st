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

{ #category : 'testing' }
CELRegexNode >> hasInstructions [
	"Whether something is made for me. The parser leaves out a part such as `(?:)` or `a{0}`, because a pattern can have thousands of them and repeat them thousands of times."

	^ true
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

{ #category : 'accessing' }
CELRegexNode >> simplest [
	"Answer the smallest node that matches the same as I do and makes the same instructions. So groups in each other such as `(?:(?:(?:a)))` do not make the tree deeper."

	^ self
]
