"
I am what an expression gives when it has no value: a CELFailure or a CELUnknown. An operation with me as an argument gives me back. Only `&&`, `||`, `?:` and the macros that are built on them can do without me: `false && x` is `false`, whatever `x` is.

```smalltalk
((CELEnvironment new compile: '1 / 0') resultWith: {  }) isCELValue ""false""
```
"
Class {
	#name : 'CELNoValue',
	#superclass : 'Object',
	#category : 'CEL-Values',
	#package : 'CEL',
	#tag : 'Values'
}

{ #category : 'converting' }
CELNoValue >> asCELValueIn: aRun [

	^ self
]

{ #category : 'converting' }
CELNoValue >> asPharoValueIn: aRun [
	"I can be in a list of the program, in the place of a message that nobody can read. The program gets the error, and no list with me in it."

	^ aRun require: self
]

{ #category : 'accessing' }
CELNoValue >> atPosition: aPosition [
	"Only a failure keeps where it began."

	^ self
]

{ #category : 'testing' }
CELNoValue >> isCELValue [

	^ false
]

{ #category : 'testing' }
CELNoValue >> isFailure [

	^ false
]

{ #category : 'testing' }
CELNoValue >> isUnknown [

	^ false
]
