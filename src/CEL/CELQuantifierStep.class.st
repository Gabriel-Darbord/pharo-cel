"
I am `all` or `exists`. I treat errors and unknown values as `&&` and `||` do.

```smalltalk
(CELEnvironment extended compile: '[1, 2].all(x, x > 0)') step decisive ""false""
```
"
Class {
	#name : 'CELQuantifierStep',
	#superclass : 'CELComprehensionStep',
	#instVars : [
		'condition',
		'decisive'
	],
	#category : 'CEL-Evaluation',
	#package : 'CEL',
	#tag : 'Evaluation'
}

{ #category : 'accessing' }
CELQuantifierStep >> condition [

	^ condition
]

{ #category : 'accessing' }
CELQuantifierStep >> condition: anObject [

	condition := anObject
]

{ #category : 'accessing' }
CELQuantifierStep >> decisive [

	^ decisive
]

{ #category : 'accessing' }
CELQuantifierStep >> decisive: anObject [

	decisive := anObject
]

{ #category : 'private' }
CELQuantifierStep >> noOverload: aValue [

	^ self
		  noOverloadOf: (decisive
				   ifTrue: [ 'exists' ]
				   ifFalse: [ 'all' ])
		  for: { aValue }
]

{ #category : 'private' }
CELQuantifierStep >> valueOver: elements of: aValue in: aRun [

	| failure unknown |
	1 to: elements size do: [ :index |
			| value |
			self bindElement: index of: elements from: aValue in: aRun.
			value := condition valueIn: aRun.
			value == decisive ifTrue: [ ^ value ].
			value == decisive not ifFalse: [
					value isCELValue
						ifTrue: [ failure ifNil: [ failure := self noOverload: value ] ]
						ifFalse: [
								value isUnknown
									ifTrue: [ unknown := unknown
																	  ifNil: [ value ]
																	  ifNotNil: [ unknown mergedWith: value ] ]
									ifFalse: [ failure ifNil: [ failure := value ] ] ] ] ].
	^ unknown ifNil: [ failure ifNil: [ decisive not ] ]
]
