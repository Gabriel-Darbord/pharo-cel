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
		'isLazy',
		'spendingRule'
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
	"The cost is nil, a number, or a block that gets one array with the sizes of the arguments."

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

{ #category : 'estimating' }
CELOverload >> estimatedCostFor: shapes [
	"Answer a CELRange for what a call costs."

	| cost |
	cost := costRule
		        ifNil: [ CELRange exactly: 1 ]
		        ifNotNil: [ (costRule value: (shapes collect: [ :shape | shape size ])) asCELRange ceiling ].
	^ cost + (CELRange from: 0 to: (self estimatedSpendingFor: shapes) largest)
]

{ #category : 'estimating' }
CELOverload >> estimatedSpendingFor: shapes [

	| spending |
	spending := implementation estimatedSpendingFor: shapes.
	^ spendingRule
		  ifNil: [ spending ]
		  ifNotNil: [ spending + (spendingRule value: shapes) ]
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
	implementation := CELMissingImplementation new.
	isMember := false.
	isDeclared := true.
	isLazy := false
]

{ #category : 'estimating' }
CELOverload >> shapeOfResultFor: shapes [

	| sizes |
	sizes := sizeRule ifNotNil: [ sizeRule value: shapes ].
	sizes ifNotNil: [ sizes isCollection ifFalse: [ sizes := { sizes } ] ].
	^ implementation shapeOfResult: resultType sizes: (sizes ifNil: [ #(  ) ]) parameters: parameterTypes shapes: shapes
]

{ #category : 'accessing' }
CELOverload >> size: aBlock [
	"The block gets the sizes of the arguments, as the block for the cost does. It answers a CELRange or a number: the size of my result."

	sizeRule := aBlock ifNotNil: [ [ :shapes | (aBlock value: (shapes collect: [ :shape | shape size ])) asCELRange ] ]
]

{ #category : 'accessing' }
CELOverload >> sizeRule [

	^ sizeRule
]

{ #category : 'accessing' }
CELOverload >> sizeRule: anObject [

	sizeRule := anObject
]

{ #category : 'accessing' }
CELOverload >> spendingRule: aBlock [
	"The block gets the shapes of the arguments. It answers the most that my implementation spends itself, beside my cost."

	spendingRule := aBlock
]

{ #category : 'evaluating' }
CELOverload >> valueWithArguments: values in: aRun [

	aRun spend: (self costOf: values).
	^ implementation valueWithArguments: values in: aRun
]
