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
CELMessageStep >> valueAt: anInteger in: aRun [
	"Answer what the message keeps for the field, myself if an optional value has nothing for it, or no value. A failure of the field is where its value is."

	| step value |
	step := values at: anInteger.
	value := step valueIn: aRun.
	value isCELValue ifFalse: [ ^ value ].
	(optionalIndexes includes: anInteger) ifTrue: [
			value celType == CELType optional ifFalse: [ ^ self noOverloadOf: '{?}' for: { value } ].
			value := value valueIfNone: [ ^ self ] ].
	value := self valueOfField: (fields at: anInteger) for: value in: aRun.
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
				ifTrue: [ value == self ifFalse: [ found at: (fields at: index) put: value ] ]
				ifFalse: [
						value isFailure ifTrue: [ ^ value ].
						unknown := self unknownOf: value with: unknown ] ].
	unknown ifNotNil: [ ^ unknown ].
	result := message valueWith: found in: aRun.
	^ result isCELValue
		  ifTrue: [ result ]
		  ifFalse: [ result atPosition: position ]
]

{ #category : 'private' }
CELMessageStep >> valueOfField: aName for: aValue in: aRun [
	"An error deep in the value is an answer too, so that `false && message` stays false."

	^ [ message valueOfField: aName for: aValue in: aRun ]
		  on: CELInterruption errorsOfValues
		  do: [ :interruption | interruption result ]
]

{ #category : 'accessing' }
CELMessageStep >> values: aCollection [

	values := aCollection
]
