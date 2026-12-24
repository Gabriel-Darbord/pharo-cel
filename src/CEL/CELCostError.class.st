"
I am signaled when a rule can cost more than its environment allows, before it runs. See CELEnvironment>>#estimateLimit:.

```smalltalk
[ CELEnvironment new
	  variable: 'names' type: 'list<string>';
	  estimateLimit: 1000;
	  compile: 'names.all(a, names.all(b, a != b))' ]
	on: CELCostError
	do: [ :error | error messageText ] ""'The rule can cost any amount, and the limit is 1000'""
```
"
Class {
	#name : 'CELCostError',
	#superclass : 'CELCompilationError',
	#category : 'CEL-Errors',
	#package : 'CEL',
	#tag : 'Errors'
}

{ #category : 'signaling' }
CELCostError class >> signalIn: aString cost: aRange limit: aNumber [

	^ self signalIn: aString at: 1 problem: (String streamContents: [ :stream |
				   stream << 'The rule can cost '.
				   aRange isLimited
					   ifTrue: [ stream print: aRange largest ceiling ]
					   ifFalse: [ stream << 'any amount' ].
				   stream
					   << ', and the limit is ';
					   print: aNumber ])
]

{ #category : 'accessing' }
CELCostError >> messageText [
	"The cost is that of the whole rule, so there is no place to name."

	^ problem
]
