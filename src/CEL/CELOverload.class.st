"
I am one way to call a function: the types of the arguments, the type of the result, and what to do.

```smalltalk
(CELSignatureReader readFunction: 'string.charAt(int) -> string') printString. ""'string.charAt(int) -> string'""
```
"
Class {
	#name : 'CELOverload',
	#superclass : 'Object',
	#instVars : [
		'functionName',
		'isMember',
		'parameterTypes',
		'resultType',
		'implementation',
		'costRule',
		'sizeRule',
		'isDeclared',
		'isLazy'
	],
	#category : 'CEL-Types',
	#package : 'CEL',
	#tag : 'Types'
}

{ #category : 'instance creation' }
CELOverload class >> named: aString parameters: types result: aType [

	^ self new setName: aString parameters: types result: aType
]

{ #category : 'testing' }
CELOverload >> accepts: types [
	"Whether arguments of these types, as seen while a rule runs, can be mine."

	types size = parameterTypes size ifFalse: [ ^ false ].
	parameterTypes with: types do: [ :mine :type | (mine accepts: type) ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'initialization' }
CELOverload >> beMember [
	"The first parameter is the value that the function is called on."

	isMember := true
]

{ #category : 'accessing' }
CELOverload >> cost: aCost [
	"The cost is nil, a number, or a block that gets the sizes of the arguments."

	costRule := aCost isNumber
		            ifTrue: [ [ :sizes | aCost ] ]
		            ifFalse: [ aCost ]
]

{ #category : 'evaluating' }
CELOverload >> costOf: values [

	costRule ifNil: [ ^ 1 ].
	^ (costRule value: (values collect: [ :each | each celSize ])) ceiling
]

{ #category : 'accessing' }
CELOverload >> costRule [

	^ costRule
]

{ #category : 'accessing' }
CELOverload >> costRule: anObject [

	costRule := anObject
]

{ #category : 'accessing' }
CELOverload >> functionName [

	^ functionName
]

{ #category : 'comparing' }
CELOverload >> hasSameSignatureAs: anOverload [

	^ functionName = anOverload functionName and: [
		  isMember = anOverload isMember and: [ parameterTypes = anOverload parameterTypes ] ]
]

{ #category : 'accessing' }
CELOverload >> implementation [

	^ implementation
]

{ #category : 'accessing' }
CELOverload >> implementation: anObject [

	implementation := anObject
]

{ #category : 'accessing' }
CELOverload >> isDeclared [

	^ isDeclared
]

{ #category : 'accessing' }
CELOverload >> isDeclared: anObject [

	isDeclared := anObject
]

{ #category : 'accessing' }
CELOverload >> isLazy [
	"Whether my implementation gets a block for the last argument."

	^ isLazy
]

{ #category : 'accessing' }
CELOverload >> isLazy: anObject [

	isLazy := anObject
]

{ #category : 'accessing' }
CELOverload >> isMember [

	^ isMember
]

{ #category : 'accessing' }
CELOverload >> parameterTypes [

	^ parameterTypes
]

{ #category : 'printing' }
CELOverload >> printOn: aStream [

	| arguments |
	arguments := parameterTypes.
	isMember ifTrue: [
			aStream
				print: arguments first;
				<< '.'.
			arguments := arguments allButFirst ].
	aStream << functionName << '('.
	arguments do: [ :type | aStream print: type ] separatedBy: [ aStream << ',' ].
	aStream << ') -> '.
	aStream print: resultType
]

{ #category : 'accessing' }
CELOverload >> resultType [

	^ resultType
]

{ #category : 'initialization' }
CELOverload >> setName: aString parameters: types result: aType [

	functionName := aString.
	parameterTypes := types.
	resultType := aType.
	isMember := false.
	isDeclared := true.
	isLazy := false
]

{ #category : 'accessing' }
CELOverload >> sizeRule [

	^ sizeRule
]

{ #category : 'accessing' }
CELOverload >> sizeRule: anObject [

	sizeRule := anObject
]

{ #category : 'evaluating' }
CELOverload >> valueWithArguments: values in: aRun [

	aRun spend: (self costOf: values).
	^ implementation valueWithArguments: values in: aRun
]
