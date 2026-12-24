"
I run the examples in the comments of the classes. An example is a block of code marked `smalltalk`. A comment after an expression is the text of its value, or the class and the message of the error that it signals.

```smalltalk
3 + 4. ""7""
1 / 0 ""ZeroDivide: ""
```
"
Class {
	#name : 'CELCommentTest',
	#superclass : 'TestCase',
	#category : 'CEL-Tests-Tests',
	#package : 'CEL-Tests',
	#tag : 'Tests'
}

{ #category : 'private' }
CELCommentTest >> commentedClasses [

	^ #( 'CEL' 'CEL-Tests' ) flatCollect: [ :name | (PackageOrganizer default packageNamed: name) definedClasses ]
]

{ #category : 'private' }
CELCommentTest >> declarationsFor: aString [
	"The variables of an example are not declared in it, as in a playground."

	| names |
	(aString trimLeft beginsWith: '|') ifTrue: [ ^ '' ].
	names := (aString substrings: ' ' , String lf , String tab) overlappingPairsCollect: [ :first :second | second = ':=' ifTrue: [ first ] ].
	^ '| {1} |' format: { (' ' join: (names copyWithout: nil) asSet) }
]

{ #category : 'private' }
CELCommentTest >> examplesIn: aString [
	"Answer associations between some code and the text of its value."

	| fence |
	fence := '```'.
	^ ((aString withLineEndings: String lf) splitOn: fence , 'smalltalk') allButFirst flatCollect: [ :each | self resultsIn: (each splitOn: fence) first ]
]

{ #category : 'private' }
CELCommentTest >> resultOf: aString [

	^ [ (OpalCompiler new evaluate: (self declarationsFor: aString) , aString) printString ]
		  on: Error
		  do: [ :error | error class name , ': ' , (error messageText ifNil: [ '' ]) ]
]

{ #category : 'private' }
CELCommentTest >> resultsIn: aString [
	"The code for a result is all that was written before its comment."

	| source code results |
	source := aString readStream.
	results := OrderedCollection new.
	code := String new writeStream.
	[ source atEnd ] whileFalse: [
			| mark |
			mark := nil.
			code nextPutAll: (source upToAnyOf: '"''' do: [ :found | mark := found ]).
			mark = $" ifTrue: [ results add: code contents -> (self textIn: source) ].
			mark = $' ifTrue: [
					code
						nextPut: mark;
						nextPutAll: (source upTo: mark);
						nextPut: mark ] ].
	^ results
]

{ #category : 'tests' }
CELCommentTest >> testExamples [

	| failures |
	failures := OrderedCollection new.
	self commentedClasses do: [ :class |
			(self examplesIn: class comment) do: [ :example |
					| result |
					result := self resultOf: example key.
					result = example value ifFalse: [ failures add: {
									class name.
									example value.
									result } ] ] ].
	self assertEmpty: failures
]

{ #category : 'tests' }
CELCommentTest >> testResultsAreFound [

	self
		assertCollection: (self examplesIn: 'Look: ```smalltalk x := ''a"b''. x size. "3" x "''a""b''" ``` ') asArray
		equals: {
				(' x := ''a"b''. x size. ' -> '3').
				(' x := ''a"b''. x size.  x ' -> '''a"b''') }
]

{ #category : 'private' }
CELCommentTest >> textIn: aStream [
	"Answer the rest of a comment. A quote in it is written twice."

	| text |
	text := aStream upTo: $".
	^ (aStream peekFor: $") ifTrue: [ text , '"' , (self textIn: aStream) ] ifFalse: [ text ]
]
