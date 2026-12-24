"
I run an overload by sending a message to the library that declares it. The method gets the values as CEL has them, and answers one. If it has one argument more than the function, that is the CELRun.

```smalltalk
(CELMethodImplementation library: CELStringsLibrary new selector: #trim:) valueWithArguments: #( ' a ' ) in: nil ""'a'""
```
"
Class {
	#name : 'CELMethodImplementation',
	#superclass : 'Object',
	#instVars : [
		'library',
		'selector'
	],
	#category : 'CEL-Library',
	#package : 'CEL',
	#tag : 'Library'
}

{ #category : 'instance creation' }
CELMethodImplementation class >> library: aLibrary selector: aSelector [

	^ self new setLibrary: aLibrary selector: aSelector
]

{ #category : 'estimating' }
CELMethodImplementation >> estimatedSpendingFor: shapes [
	"The library says it in a rule of its own."

	^ CELRange exactly: 0
]

{ #category : 'printing' }
CELMethodImplementation >> printOn: aStream [

	super printOn: aStream.
	aStream
		<< '(';
		print: library class;
		<< ' ';
		<< selector;
		<< ')'
]

{ #category : 'initialization' }
CELMethodImplementation >> setLibrary: aLibrary selector: aSelector [

	library := aLibrary.
	selector := aSelector
]

{ #category : 'estimating' }
CELMethodImplementation >> shapeOfResult: aType sizes: sizes parameters: types shapes: shapes [
	"A function of a library only moves the values of which it does not know the type: it answers one of its arguments, or puts them into a list or a map."

	| parameters |
	aType isDyn ifTrue: [ ^ shapes allButFirst inject: shapes first into: [ :all :shape | all or: shape ] ].
	parameters := CELParameterShapes new.
	types with: shapes do: [ :type :shape | parameters bind: type to: shape ].
	^ parameters shapeOf: aType sizes: sizes
]

{ #category : 'evaluating' }
CELMethodImplementation >> valueWithArguments: values in: aRun [

	^ library perform: selector withArguments: values
]
