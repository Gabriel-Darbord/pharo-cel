"
I run an overload that a program added with a block. The block gets plain objects of Pharo, and I check that its result has the type that was declared. An error in the block becomes an error of the rule.
"
Class {
	#name : 'CELBlockImplementation',
	#superclass : 'Object',
	#instVars : [
		'block',
		'resultType'
	],
	#category : 'CEL-Library',
	#package : 'CEL',
	#tag : 'Library'
}

{ #category : 'instance creation' }
CELBlockImplementation class >> block: aBlock result: aType [

	^ self new setBlock: aBlock result: aType
]

{ #category : 'initialization' }
CELBlockImplementation >> setBlock: aBlock result: aType [

	block := aBlock.
	resultType := aType
]

{ #category : 'evaluating' }
CELBlockImplementation >> valueWithArguments: values in: aRun [
	"The block gets objects of Pharo, as if there were no rule. When it fails, the rule has an error and the program goes on. What failed is told to the program only."

	| arguments result |
	arguments := values collect: [ :each | each asPharoValueIn: aRun ].
	result := [ block valueWithArguments: arguments ]
		          on: Error - CELInterruption
		          do: [ :error | ^ CELFailure kind: #functionError message: 'The function failed' cause: error ].
	^ resultType valueOf: result named: 'The result of the function' in: aRun
]
