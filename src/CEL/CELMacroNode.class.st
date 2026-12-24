"
I am what a macro makes of a call. A macro does not get the values of its arguments, but the arguments as they are written: `roles.exists(r, r == ""editor"")` declares the variable `r`.

I keep the call as it was written, and print it. Other implementations rewrite a macro as a loop in terms of simpler nodes. My subclasses say directly what the macro does, so that it can be checked, explained and run as one step.

```smalltalk
(CELEnvironment extended parse: 'has({}.a)') call ""has({}.a)""
```
"
Class {
	#name : 'CELMacroNode',
	#superclass : 'CELNode',
	#instVars : [
		'call'
	],
	#category : 'CEL-Tree',
	#package : 'CEL',
	#tag : 'Tree'
}

{ #category : 'accessing' }
CELMacroNode >> call [

	^ call
]

{ #category : 'accessing' }
CELMacroNode >> call: anObject [

	call := anObject
]

{ #category : 'accessing' }
CELMacroNode >> precedence [

	^ 8
]

{ #category : 'testing' }
CELMacroNode >> startsWithDigit [

	^ call startsWithDigit
]
