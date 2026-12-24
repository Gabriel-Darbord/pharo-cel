"
I am a type whose variables can hold `null`, such as `timestamp`, and the types that a program adds. I behave as the first type checkers of CEL did, and other implementations kept that.

```smalltalk
CELType duration accepts: CELType null ""false""
```
"
Class {
	#name : 'CELNullableType',
	#superclass : 'CELType',
	#category : 'CEL-Types',
	#package : 'CEL',
	#tag : 'Types'
}

{ #category : 'testing' }
CELNullableType >> isNullable [

	^ true
]
