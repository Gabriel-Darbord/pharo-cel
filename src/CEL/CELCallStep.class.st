"
I call a function. The types of the arguments say which overload runs. I remember the last one, because a rule nearly always sees the same types.

An error in an argument is my answer, and so is an unknown value, but an error counts more.

```smalltalk
(CELEnvironment extended compile: '1 + 1') step name ""'_+_'""
```
"
Class {
	#name : 'CELCallStep',
	#superclass : 'CELStep',
	#instVars : [
		'name',
		'arguments',
		'overloads',
		'lastDispatch'
	],
	#category : 'CEL-Evaluation',
	#package : 'CEL',
	#tag : 'Evaluation'
}

{ #category : 'accessing' }
CELCallStep >> arguments [

	^ arguments
]

{ #category : 'private' }
CELCallStep >> callWith: values in: aRun [

	| value |
	value := ((self overloadFor: values) ifNil: [
			          aRun spend: 1.
			          ^ self noOverloadOf: name for: values ]) valueWithArguments: values in: aRun.
	^ value isCELValue
		  ifTrue: [ value ]
		  ifFalse: [ value atPosition: position ]
]

{ #category : 'private' }
CELCallStep >> dispatch: anArray fits: values [

	1 to: values size do: [ :index | (values at: index) celType == (anArray at: index) ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'accessing' }
CELCallStep >> name [

	^ name
]

{ #category : 'private' }
CELCallStep >> overloadFor: values [
	"The last dispatch is one object, so that two processes cannot mix theirs."

	| last types overload |
	last := lastDispatch.
	(last isNotNil and: [ self dispatch: last fits: values ]) ifTrue: [ ^ last last ].
	types := values collect: [ :each | each celType ].
	overload := overloads detect: [ :each | each accepts: types ] ifNone: [ ^ nil ].
	lastDispatch := types copyWith: overload.
	^ overload
]

{ #category : 'accessing' }
CELCallStep >> overloads [

	^ overloads
]

{ #category : 'initialization' }
CELCallStep >> setName: aString arguments: anArray overloads: aCollection [

	name := aString.
	arguments := anArray.
	overloads := aCollection
]

{ #category : 'evaluating' }
CELCallStep >> valueIn: aRun [

	| values unknown |
	values := Array new: arguments size.
	1 to: arguments size do: [ :index |
			| value |
			value := (arguments at: index) valueIn: aRun.
			value isCELValue ifFalse: [
					value isFailure ifTrue: [ ^ value ].
					unknown := unknown ifNil: [ value ] ifNotNil: [ unknown mergedWith: value ] ].
			values at: index put: value ].
	^ unknown ifNil: [ self callWith: values in: aRun ]
]
