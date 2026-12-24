"
I am signalled when a rule needs more than it may: it costs more than the limit of its environment. No operator of a rule can hide me.

```smalltalk
(CELEnvironment new
	 limit: 3;
	 compile: '[1, 2, 3].size() > 2 || true') valueWith: {  } ""CELLimitExceeded: The rule costs more than 3""
```
"
Class {
	#name : 'CELLimitExceeded',
	#superclass : 'CELInterruption',
	#instVars : [
		'limit'
	],
	#category : 'CEL-Errors',
	#package : 'CEL',
	#tag : 'Errors'
}

{ #category : 'accessing' }
CELLimitExceeded >> failure: aFailure [

	result := aFailure.
	self messageText: aFailure messageText
]

{ #category : 'accessing' }
CELLimitExceeded >> limit [

	^ limit
]

{ #category : 'accessing' }
CELLimitExceeded >> limit: anObject [

	limit := anObject
]
