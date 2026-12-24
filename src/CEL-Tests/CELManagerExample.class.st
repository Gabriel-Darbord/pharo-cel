"
I am a person with a budget. A rule can use what I declare and what a person declares.

```smalltalk
(CELManagerExample named: 'Grace' age: 60) budget: 1000
```
"
Class {
	#name : 'CELManagerExample',
	#superclass : 'CELPersonExample',
	#instVars : [
		'budget'
	],
	#category : 'CEL-Tests-Examples',
	#package : 'CEL-Tests',
	#tag : 'Examples'
}

{ #category : 'accessing' }
CELManagerExample >> budget [

	<celField: 'double'>
	^ budget
]

{ #category : 'accessing' }
CELManagerExample >> budget: aNumber [

	budget := aNumber
]

{ #category : 'testing' }
CELManagerExample >> canEdit: aDocument [
	"The pragma says the same again, which changes nothing."

	<celMethod: 'canEdit(CELDocumentExample) -> bool'>
	^ true
]
