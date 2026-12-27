"
I am the shortest way to use the Common Expression Language.

```smalltalk
CEL evaluate: '[1, 2, 3].filter(x, x > 1).size()'. ""2""
CEL evaluate: 'name.startsWith(""A"") && age >= 18' with: { 'name' -> 'Ada'. 'age' -> 36 } ""true""
```

For a rule that runs more than once, for one whose types are to be checked, and for one that was written by somebody you do not trust, use a CELEnvironment.
"
Class {
	#name : 'CEL',
	#superclass : 'Object',
	#category : 'CEL-Evaluation',
	#package : 'CEL',
	#tag : 'Evaluation'
}

{ #category : 'class initialization' }
CEL class >> codeChanged: anAnnouncement [
	"A method of this package changed, or one of a library of the program. This is so when a new version is loaded, too."

	((anAnnouncement affectsMethodsDefinedInPackage: self package) or: [
		 anAnnouncement methodClass instanceSide includesBehavior: CELLibrary ]) ifTrue: [ self reset ]
]

{ #category : 'evaluating' }
CEL class >> evaluate: aString [

	^ self evaluate: aString with: Dictionary new
]

{ #category : 'evaluating' }
CEL class >> evaluate: aString with: aDictionary [
	"The dictionary, or an array of associations, gives the values of the variables. Nothing is checked before the rule runs."

	| environment bindings |
	environment := CELEnvironment extended.
	bindings := aDictionary asDictionary.
	bindings keysDo: [ :name | environment variable: name type: CELType dyn ].
	^ (environment compileUnchecked: aString) valueWith: bindings
]

{ #category : 'class initialization' }
CEL class >> initialize [
	"A load of my first version finds what an older one kept. Later I hear of each change. The baseline cannot tell me: Metacello does not read it again when it loads a new version over an old one."

	| announcer |
	announcer := self class codeChangeAnnouncer.
	announcer unsubscribe: self.
	#( MethodAdded MethodModified MethodRemoved ) do: [ :name |
		announcer weak when: (self environment at: name) send: #codeChanged: to: self ].
	self reset
]

{ #category : 'class initialization' }
CEL class >> reset [
	"Forget what the classes of this package made once and keep for all rules. I do it when their code changes, because the code of a new version can need something else than what the old one kept. An environment and a rule stay as they are, so make those of an old version again."

	<script>
	CELEnvironment forgetTypeConstants.
	{
		CELDurationFormat.
		CELFormatter.
		CELInterruption.
		CELLibrary.
		CELMessageType.
		CELOperatorNode.
		CELRegexCaseFolding.
		CELRegexCharacterSet.
		CELScanner.
		CELTimeZone } do: [ :class | class reset ]
]
