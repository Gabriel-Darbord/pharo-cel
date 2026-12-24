"
I send a message to the first argument of a function, which is an object of the program. The other arguments go with the message. The class of the object declared it: see CELObjectType.

```smalltalk
(CELEnvironment new
	 declare: Point with: [ :type | type method: 'length() -> double' selector: #r ];
	 variable: 'p' type: Point;
	 compile: 'p.length()') valueWith: { 'p' -> (3 @ 4) } ""5.0""
```
"
Class {
	#name : 'CELMessageImplementation',
	#superclass : 'CELProgramImplementation',
	#instVars : [
		'selector'
	],
	#category : 'CEL-Library',
	#package : 'CEL',
	#tag : 'Library'
}

{ #category : 'instance creation' }
CELMessageImplementation class >> selector: aSymbol result: aType [

	^ self new
		  selector: aSymbol;
		  resultType: aType;
		  yourself
]

{ #category : 'testing' }
CELMessageImplementation >> doesSameAs: anImplementation [

	^ selector = anImplementation selector
]

{ #category : 'evaluating' }
CELMessageImplementation >> resultWithArguments: anArray [

	^ anArray first perform: selector withArguments: anArray allButFirst
]

{ #category : 'accessing' }
CELMessageImplementation >> selector [

	^ selector
]

{ #category : 'initialization' }
CELMessageImplementation >> selector: aSymbol [

	selector := aSymbol
]
