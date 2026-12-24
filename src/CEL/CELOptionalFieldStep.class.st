"
I read a field that may be missing: `a.?b`.

```smalltalk
(CELEnvironment extended compile: '{""a"": 1}.?b') step class ""CELOptionalFieldStep""
```
"
Class {
	#name : 'CELOptionalFieldStep',
	#superclass : 'CELFieldStep',
	#category : 'CEL-Evaluation',
	#package : 'CEL',
	#tag : 'Evaluation'
}

{ #category : 'private' }
CELOptionalFieldStep >> read: aValue in: aRun [

	^ aValue celType == CELType optional
		  ifTrue: [ aValue celFieldAt: field in: aRun ]
		  ifFalse: [ aValue celOptionalFieldAt: field in: aRun ]
]
