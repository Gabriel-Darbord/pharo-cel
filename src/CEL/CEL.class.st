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
