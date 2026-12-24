"
I add the macro `cel.bind(name, value, expression)`, which gives a name to a value that an expression needs several times. The value is computed when it is first needed.

```smalltalk
CEL evaluate: 'cel.bind(n, size(""hello""), n * n)' ""25""
```
"
Class {
	#name : 'CELBindingsLibrary',
	#superclass : 'CELLibrary',
	#category : 'CEL-Library',
	#package : 'CEL',
	#tag : 'Library'
}

{ #category : 'testing' }
CELBindingsLibrary class >> isExtra [

	^ true
]

{ #category : 'accessing' }
CELBindingsLibrary >> macros [

	^ { (CELMacro function: 'cel.bind' arguments: 3 expansion: [ :call |
			   (call newNode: CELBindNode)
				   name: (call variable: 1);
				   value: (call argument: 2);
				   body: (call argument: 3);
				   yourself ]) }
]
