"
I am signaled when the types of an expression cannot work, before the rule runs.

```smalltalk
[ CELEnvironment new compile: '1 + ""a""' ]
	on: CELTypeError
	do: [ :error | error messageText ]. ""'Line 1, column 3: """"+"""" cannot be applied to (int, string)'""
```
"
Class {
	#name : 'CELTypeError',
	#superclass : 'CELCompilationError',
	#category : 'CEL-Errors',
	#package : 'CEL',
	#tag : 'Errors'
}
