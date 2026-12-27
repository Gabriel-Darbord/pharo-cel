"
I write a value for a person who reads why a rule gave its result. A long value is cut, and an object of the program is only named, because a rule can see nothing else of it.

```smalltalk
CELDescriber textOf: (1 to: 100) in: CELEnvironment new ""'[1, 2, 3, 4, 5, and 95 more]'""
```
"
Class {
	#name : 'CELDescriber',
	#superclass : 'Object',
	#instVars : [
		'stream',
		'run',
		'level'
	],
	#category : 'CEL-Explanation',
	#package : 'CEL',
	#tag : 'Explanation'
}

{ #category : 'accessing' }
CELDescriber class >> maximumLevel [

	^ 3
]

{ #category : 'accessing' }
CELDescriber class >> maximumParts [
	"How many elements of a list or a map are written."

	^ 5
]

{ #category : 'accessing' }
CELDescriber class >> maximumSize [
	"How many characters of a text are written."

	^ 60
]

{ #category : 'private' }
CELDescriber class >> runIn: anEnvironment [
	"What an explanation reads has no limit, because it looks at a few parts only."

	^ CELRun of: anEnvironment bindings: Dictionary new limit: Float infinity
]

{ #category : 'instance creation' }
CELDescriber class >> textOf: aValue in: anEnvironment [

	^ String streamContents: [ :stream |
			  self new
				  setStream: stream run: (self runIn: anEnvironment);
				  describe: aValue ]
]

{ #category : 'private' }
CELDescriber >> attempt: aBlock [
	"Answer the value of the block, or the failure that stopped it. An explanation shows what is wrong in a message, and does not stop there."

	^ aBlock
		  on: CELInterruption
		  do: [ :interruption | interruption result ]
]

{ #category : 'writing' }
CELDescriber >> describe: aValue [
	"Failures and unknown values describe themselves too."

	aValue celDescribeWith: self
]

{ #category : 'initialization' }
CELDescriber >> setStream: aStream run: aRun [

	stream := aStream.
	run := aRun.
	level := 0
]

{ #category : 'writing' }
CELDescriber >> write: aString [

	stream << aString
]

{ #category : 'writing' }
CELDescriber >> writeAny: anAny [
	"A message that cannot be read shows its type."

	| value |
	value := anAny unpackedIn: run.
	self write: 'Any('.
	value isCELValue
		ifTrue: [ self describe: value ]
		ifFalse: [ self write: anAny typeName ].
	self write: ')'
]

{ #category : 'writing' }
CELDescriber >> writeList: aCollection [

	self
		writeParts: aCollection size
		from: $[
		to: $]
		with: [ :index | self describe: (aCollection celElementAt: index in: run) ]
]

{ #category : 'writing' }
CELDescriber >> writeList: anArray of: aKind [
	"The values that a message keeps are not always those that a rule reads."

	self
		writeParts: anArray size
		from: $[
		to: $]
		with: [ :index | aKind describe: (anArray at: index) with: self ]
]

{ #category : 'writing' }
CELDescriber >> writeLiteral: aValue [

	aValue celPrintOn: stream
]

{ #category : 'writing' }
CELDescriber >> writeMap: aMap [

	| keys |
	keys := aMap keysIn: run.
	self
		writeParts: keys size
		from: ${
		to: $}
		with: [ :index |
				| key |
				key := keys at: index.
				self describe: key.
				stream << ': '.
				self describe: (aMap at: key in: run ifAbsent: [ CELFailure noSuchKey ]) ]
]

{ #category : 'writing' }
CELDescriber >> writeMap: aMap of: aKind [

	| keys |
	keys := aMap keysIn: run.
	self
		writeParts: keys size
		from: ${
		to: $}
		with: [ :index |
				self describe: (keys at: index).
				stream << ': '.
				aKind describe: (aMap values at: index) with: self ]
]

{ #category : 'writing' }
CELDescriber >> writeMessage: aMessage [
	"Only the fields that are set are there, so that one sees what `has` answers."

	| type fields |
	type := aMessage celType.
	fields := type orderedFields reject: [ :field | (self attempt: [ aMessage isSet: field in: run ]) == false ].
	stream << type runtimeName.
	self
		writeParts: fields size
		from: ${
		to: $}
		with: [ :index |
				| field value |
				field := fields at: index.
				value := self attempt: [ aMessage keptValueOf: field in: run ].
				stream << field name << ': '.
				value isCELValue
					ifTrue: [ field kind describe: value with: self ]
					ifFalse: [ self describe: value ] ]
]

{ #category : 'private' }
CELDescriber >> writeParts: aSize from: aCharacter to: anotherCharacter with: aBlock [

	stream nextPut: aCharacter.
	level = self class maximumLevel
		ifTrue: [ stream << '...' ]
		ifFalse: [
				| shown |
				level := level + 1.
				shown := aSize min: self class maximumParts.
				(1 to: shown) do: aBlock separatedBy: [ stream << ', ' ].
				aSize > shown ifTrue: [
						stream << ', and ';
							print: aSize - shown;
							<< ' more' ].
				level := level - 1 ].
	stream nextPut: anotherCharacter
]

{ #category : 'writing' }
CELDescriber >> writeText: aString [
	"The marks show where the text begins and ends, also when it is cut."

	| maximum |
	maximum := self class maximumSize.
	aString size <= maximum ifTrue: [ ^ self writeLiteral: aString ].
	self writeLiteral: (aString first: maximum).
	stream << ' and ';
		print: aString size - maximum;
		<< ' more'
]
