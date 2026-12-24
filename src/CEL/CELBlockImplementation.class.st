"
I run a function that the program wrote as a block. The block gets the arguments as objects of Pharo.

```smalltalk
(CELEnvironment new
	 function: 'twice(int) -> int' do: [ :number | number * 2 ];
	 compile: 'twice(4)') valueWith: {  } ""8""
```
"
Class {
	#name : 'CELBlockImplementation',
	#superclass : 'CELProgramImplementation',
	#instVars : [
		'block'
	],
	#category : 'CEL-Library',
	#package : 'CEL',
	#tag : 'Library'
}

{ #category : 'instance creation' }
CELBlockImplementation class >> block: aBlock result: aType [

	^ self new
		  block: aBlock;
		  resultType: aType;
		  yourself
]

{ #category : 'initialization' }
CELBlockImplementation >> block: aBlock [

	block := aBlock
]

{ #category : 'evaluating' }
CELBlockImplementation >> resultWithArguments: anArray [

	^ block valueWithArguments: anArray
]

{ #category : 'initialization' }
CELBlockImplementation >> setBlock: aBlock result: aType [

	block := aBlock.
	resultType := aType
]
