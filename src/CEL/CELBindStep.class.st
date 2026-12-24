"
I evaluate the body of a `cel.bind` or a `cel.block`. I only mark that its variables have no value yet.

```smalltalk
(CELEnvironment extended compile: 'cel.bind(x, 1 + 1, x * x)') step class ""CELBindStep""
```
"
Class {
	#name : 'CELBindStep',
	#superclass : 'CELStep',
	#instVars : [
		'indexes',
		'body'
	],
	#category : 'CEL-Evaluation',
	#package : 'CEL',
	#tag : 'Evaluation'
}

{ #category : 'accessing' }
CELBindStep >> body [

	^ body
]

{ #category : 'accessing' }
CELBindStep >> body: anObject [

	body := anObject
]

{ #category : 'accessing' }
CELBindStep >> indexes [

	^ indexes
]

{ #category : 'accessing' }
CELBindStep >> indexes: anObject [

	indexes := anObject
]

{ #category : 'evaluating' }
CELBindStep >> valueIn: aRun [

	indexes do: [ :index | aRun localAt: index put: aRun ].
	^ body valueIn: aRun
]
