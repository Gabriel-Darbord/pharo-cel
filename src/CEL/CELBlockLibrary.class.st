"
I add `cel.block`, which tools write when they take out the parts that an expression has several times. Nobody writes it by hand. `cel.index(0)` is the first value of the block. `cel.iterVar` and `cel.accuVar` stand for the names of the variables of macros.

```smalltalk
CEL evaluate: 'cel.block([1 + 2, cel.index(0) * 2], cel.index(1) + cel.index(0))' ""9""
```
"
Class {
	#name : 'CELBlockLibrary',
	#superclass : 'CELLibrary',
	#category : 'CEL-Library',
	#package : 'CEL',
	#tag : 'Library'
}

{ #category : 'testing' }
CELBlockLibrary class >> isExtra [

	^ true
]

{ #category : 'macros' }
CELBlockLibrary >> blockFor: aCall [

	^ (aCall newNode: CELBlockNode)
		  slots: ((aCall argument: 1) listElements ifNil: [
					   aCall signal: 'The macro "block" needs a list of values first' at: (aCall argument: 1) expected: 'a list' ]);
		  body: (aCall argument: 2);
		  yourself
]

{ #category : 'accessing' }
CELBlockLibrary >> macros [

	^ {
		  (CELMacro function: 'cel.block' arguments: 2 expansion: [ :call | self blockFor: call ]).
		  (CELMacro
			   function: 'cel.index'
			   arguments: 1
			   expansion: [ :call | call expandedTo: (call name: '@index' , (call wholeNumber: 1) printString) ]).
		  (self variableMacro: 'cel.iterVar' prefix: '@it').
		  (self variableMacro: 'cel.accuVar' prefix: '@ac') }
]

{ #category : 'macros' }
CELBlockLibrary >> variableMacro: aName prefix: aPrefix [

	^ CELMacro function: aName arguments: 2 expansion: [ :call |
			  call expandedTo: (call name: ('{1}:{2}:{3}' format: {
							    aPrefix.
							    (call wholeNumber: 1).
							    (call wholeNumber: 2) })) ]
]
