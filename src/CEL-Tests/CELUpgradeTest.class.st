"
I test that nothing of an old version stays when a new one is loaded over it.

One of my tests loads an old version, and then the new one from the directory of this repository. This replaces the code of the package `CEL`, and loses what was not exported. So the test is skipped, unless the variable `CEL_OLD_VERSION` of the process has the directory of the old version. CI does this. To run it in an image that you can throw away:

```
OSEnvironment current at: 'CEL_OLD_VERSION' put: '/path/to/a/clone/of/the/old/version'.
CELUpgradeTest suite run
```
"
Class {
	#name : 'CELUpgradeTest',
	#superclass : 'TestCase',
	#category : 'CEL-Tests-Tests',
	#package : 'CEL-Tests',
	#tag : 'Tests'
}

{ #category : 'accessing' }
CELUpgradeTest >> defaultTimeLimit [
	"One test loads the code twice."

	^ 1 minute
]

{ #category : 'private' }
CELUpgradeTest >> keptVariables [
	"Answer an association from a class to a name for each variable on the class side of the package that CEL class>>#reset has to empty. The types are made again when their class is loaded, and the program can have chosen the folders of the time zones."

	| classes |
	classes := CEL package definedClasses copyWithoutAll: {
			           CELType.
			           CELLibrary }.
	^ classes flatCollect: [ :class |
		  (class class instVarNames reject: [ :name | name = #folders ]) , class classVarNames collect: [ :name | class -> name ] ]
]

{ #category : 'private' }
CELUpgradeTest >> load: aDirectory [

	Metacello new
		baseline: 'CEL';
		repository: 'tonel://' , aDirectory fullName;
		onConflictUseIncoming;
		onUpgrade: [ :upgrade | upgrade useIncoming ];
		load: 'Core'
]

{ #category : 'tests' }
CELUpgradeTest >> testChangeOfCode [
	"Only a change of this package, or of a library, counts."

	| library |
	library := CELStringsLibrary default.
	CEL codeChanged: (MethodAdded method: Object >> #printString).
	self assert: CELStringsLibrary default identicalTo: library.
	CEL codeChanged: (MethodAdded method: CELType >> #name).
	self deny: CELStringsLibrary default identicalTo: library
]

{ #category : 'tests' }
CELUpgradeTest >> testLoadingOverAnOldVersion [
	"The function `split` stands for one that is new: the library that the old version keeps does not have it. The function `shout` is one of a version that comes later."

	| old new library |
	old := OSEnvironment current at: 'CEL_OLD_VERSION' ifAbsent: [ ^ self skip: 'This loads other code into the image' ].
	new := CELRepository directory.
	self class codeChangeAnnouncer unsubscribe: CEL.
	[
	self load: old asFileReference / 'src'.
	self deny: (CEL class includesSelector: #reset).
	CELLibrary reset.
	library := CELStringsLibrary default.
	library instVarNamed: 'functions' put: (library functions reject: [ :function | function name = 'split' ]).
	self assert: (CEL evaluate: '"a-b".replace("-", "+")') equals: 'a+b'.
	self should: [ CEL evaluate: '"a-b".split("-")' ] raise: CELEvaluationError ] ensure: [ self load: new / 'src' ].
	self assert: (CEL evaluate: '"a-b".split("-")') equals: #( 'a' 'b' ).
	CELStringsLibrary compile: 'shout: aString <cel: ''string.shout() -> string''> ^ aString asUppercase'.
	self assert: (CEL evaluate: '"a".shout()') equals: 'A'.
	CELStringsLibrary removeSelector: #shout:.
	self should: [ CEL evaluate: '"a".shout()' ] raise: CELEvaluationError
]

{ #category : 'tests' }
CELUpgradeTest >> testResetForgetsEverything [
	"A new variable that keeps something must be emptied too."

	self keptVariables do: [ :each | self write: self to: each ].
	[
		CEL reset.
		self keptVariables do: [ :each | self assert: (self valueOf: each) isNil description: each printString , ' was kept' ].
		CELLibrary allSubclasses do: [ :class | self assert: (class instVarNamed: 'default') isNil ] ] ensure: [
		self keptVariables do: [ :each | self write: nil to: each ] ]
]

{ #category : 'private' }
CELUpgradeTest >> valueOf: aVariable [

	| class name |
	class := aVariable key.
	name := aVariable value.
	^ (class hasClassVarNamed: name)
		  ifTrue: [ class readClassVariableNamed: name ]
		  ifFalse: [ class instVarNamed: name ]
]

{ #category : 'private' }
CELUpgradeTest >> write: anObject to: aVariable [

	| class name |
	class := aVariable key.
	name := aVariable value.
	(class hasClassVarNamed: name)
		ifTrue: [ class writeClassVariableNamed: name value: anObject ]
		ifFalse: [ class instVarNamed: name put: anObject ]
]
