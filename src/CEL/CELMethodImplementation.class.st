"
I run an overload by sending a message to the library that declares it. The method gets the values as CEL has them, and answers one. If it has one argument more than the function, that is the CELRun.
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

{ #category : 'evaluating' }
CELMethodImplementation >> valueWithArguments: values in: aRun [

	^ library perform: selector withArguments: values
]
