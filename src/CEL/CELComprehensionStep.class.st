"
I evaluate something for each element of a list or each key of a map.

With one variable, it is the element or the key. With two variables, they are the index and the element, or the key and its value.

```smalltalk
(CELEnvironment extended compile: '[1, 2, 3].all(x, x > 0)') step range class ""CELListStep""
```
"
Class {
	#name : 'CELComprehensionStep',
	#superclass : 'CELStep',
	#instVars : [
		'range',
		'firstIndex',
		'secondIndex',
		'turnCost'
	],
	#category : 'CEL-Evaluation',
	#package : 'CEL',
	#tag : 'Evaluation'
}

{ #category : 'accessing' }
CELComprehensionStep class >> turnCostFor: aCount [
	"What one turn costs beside what its parts spend, when so many nodes are evaluated in it. Some parts, such as numbers and `&&`, spend nothing. Many of them take time too."

	^ 1 + (aCount // 50)
]

{ #category : 'private' }
CELComprehensionStep >> bindElement: anInteger of: elements from: aValue in: aRun [

	aRun spend: turnCost.
	secondIndex ifNil: [ aRun localAt: firstIndex put: (elements celElementAt: anInteger in: aRun) ] ifNotNil: [
			aRun localAt: firstIndex put: (aValue celFirstOf: elements at: anInteger in: aRun).
			aRun localAt: secondIndex put: (aValue celSecondOf: elements at: anInteger in: aRun) ]
]

{ #category : 'accessing' }
CELComprehensionStep >> firstIndex [

	^ firstIndex
]

{ #category : 'accessing' }
CELComprehensionStep >> firstIndex: anObject [

	firstIndex := anObject
]

{ #category : 'initialization' }
CELComprehensionStep >> initialize [

	super initialize.
	turnCost := 1
]

{ #category : 'accessing' }
CELComprehensionStep >> range [

	^ range
]

{ #category : 'accessing' }
CELComprehensionStep >> range: anObject [

	range := anObject
]

{ #category : 'accessing' }
CELComprehensionStep >> secondIndex [

	^ secondIndex
]

{ #category : 'accessing' }
CELComprehensionStep >> secondIndex: anObject [

	secondIndex := anObject
]

{ #category : 'accessing' }
CELComprehensionStep >> turnCost [

	^ turnCost
]

{ #category : 'accessing' }
CELComprehensionStep >> turnCost: anInteger [

	turnCost := anInteger
]

{ #category : 'evaluating' }
CELComprehensionStep >> valueIn: aRun [

	| value elements |
	value := range valueIn: aRun.
	value isCELValue ifFalse: [ ^ value ].
	elements := value celRangeIn: aRun.
	elements isCELValue ifFalse: [ ^ elements atPosition: position ].
	^ self valueOver: elements of: value in: aRun
]

{ #category : 'private' }
CELComprehensionStep >> valueOver: elements of: aValue in: aRun [
	"The elements are a list. They are the keys if the value is a map."

	^ self subclassResponsibility
]
