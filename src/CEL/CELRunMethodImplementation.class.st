"
I am the implementation of a function by a method of a library that also gets the CELRun, because it reads elements of lists or spends more than its signature can tell.

```smalltalk
CEL evaluate: '""a-b"".split(""-"")' ""#('a' 'b')""
```
"
Class {
	#name : 'CELRunMethodImplementation',
	#superclass : 'CELMethodImplementation',
	#category : 'CEL-Library',
	#package : 'CEL',
	#tag : 'Library'
}

{ #category : 'evaluating' }
CELRunMethodImplementation >> valueWithArguments: values in: aRun [

	^ library perform: selector withArguments: (values copyWith: aRun)
]
