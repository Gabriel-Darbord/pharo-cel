"
I make the value that a message of Protobuf stands for. An optional field that has no value is left out.

```smalltalk
(CELEnvironment new compile: 'google.protobuf.Int64Value{value: 1 + 1}') step class ""CELMessageStep""
```
"
Class {
	#name : 'CELMessageStep',
	#superclass : 'CELStep',
	#instVars : [
		'message',
		'fields',
		'values',
		'optionalIndexes'
	],
	#category : 'CEL-Evaluation',
	#package : 'CEL',
	#tag : 'Evaluation'
}

{ #category : 'accessing' }
CELMessageStep >> fields: aCollection [

	fields := aCollection
]

{ #category : 'accessing' }
CELMessageStep >> message: aMessageType [

	message := aMessageType
]

{ #category : 'accessing' }
CELMessageStep >> optionalIndexes: aCollection [

	optionalIndexes := aCollection
]

{ #category : 'private' }
CELMessageStep >> put: aValue at: aField in: aDictionary [
	"The last one of the fields must come last."

	aDictionary
		removeKey: aField ifAbsent: [  ];
		at: aField put: aValue
]

{ #category : 'private' }
CELMessageStep >> valueAt: anInteger in: aRun [
	"Answer what the message keeps for the field, myself if an optional value has nothing for it, or no value. A failure of the field is where its value is."

	| step value |
	step := values at: anInteger.
	value := step valueIn: aRun.
	value isCELValue ifFalse: [ ^ value ].
	(optionalIndexes includes: anInteger) ifTrue: [
			value celType == CELType optional ifFalse: [ ^ self noOverloadOf: '{?}' for: { value } ].
			value := value valueIfNone: [ ^ self ] ].
	value := message valueOfField: (fields at: anInteger) for: value in: aRun.
	^ value isCELValue
		  ifTrue: [ value ]
		  ifFalse: [ value atPosition: step position ]
]

{ #category : 'evaluating' }
CELMessageStep >> valueIn: aRun [

	| found result unknown |
	aRun spend: 40.
	found := OrderedDictionary new.
	1 to: values size do: [ :index |
			| value |
			value := self valueAt: index in: aRun.
			value isCELValue
				ifTrue: [ value == self ifFalse: [ self put: value at: (fields at: index) in: found ] ]
				ifFalse: [
						value isFailure ifTrue: [ ^ value ].
						unknown := self unknownOf: value with: unknown ] ].
	unknown ifNotNil: [ ^ unknown ].
	result := message valueWith: found in: aRun.
	^ result isCELValue
		  ifTrue: [ result ]
		  ifFalse: [ result atPosition: position ]
]

{ #category : 'accessing' }
CELMessageStep >> values: aCollection [

	values := aCollection
]
