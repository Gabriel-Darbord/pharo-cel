"
I add the macros with two variables: an index and an element for a list, a key and a value for a map. They are `all`, `exists`, `existsOne`, `transformList`, `transformMap` and `transformMapEntry`.

```smalltalk
CEL evaluate: '{""a"": 1, ""b"": 2}.all(k, v, size(k) <= v)' ""true""
```
"
Class {
	#name : 'CELComprehensionsLibrary',
	#superclass : 'CELLibrary',
	#category : 'CEL-Library',
	#package : 'CEL',
	#tag : 'Library'
}

{ #category : 'testing' }
CELComprehensionsLibrary class >> isExtra [

	^ true
]

{ #category : 'macros' }
CELComprehensionsLibrary >> entriesOf: aCall givesEntry: aBoolean [

	^ (aCall comprehension: CELMapEntriesNode variables: 2)
		  givesEntry: aBoolean;
		  yourself
]

{ #category : 'accessing' }
CELComprehensionsLibrary >> macros [

	^ {
		  (self quantifier: 'all' kind: #all).
		  (self quantifier: 'exists' kind: #exists).
		  (self quantifier: 'exists_one' kind: #existsOne).
		  (self quantifier: 'existsOne' kind: #existsOne) }
	  , (self transformer: 'transformList' with: [ :call | call comprehension: CELCollectNode variables: 2 ])
	  , (self transformer: 'transformMap' with: [ :call | self entriesOf: call givesEntry: false ])
	  , (self transformer: 'transformMapEntry' with: [ :call | self entriesOf: call givesEntry: true ])
]

{ #category : 'macros' }
CELComprehensionsLibrary >> quantifier: aName kind: aSymbol [

	^ CELMacro member: aName arguments: 3 expansion: [ :call |
			  (call comprehension: CELQuantifierNode variables: 2)
				  kind: aSymbol;
				  condition: (call argument: 3);
				  yourself ]
]

{ #category : 'macros' }
CELComprehensionsLibrary >> transformer: aName with: aBlock [
	"Answer the macros without a filter and with one. The block makes the node."

	^ {
		  (CELMacro member: aName arguments: 3 expansion: [ :call |
				   (aBlock value: call)
					   transform: (call argument: 3);
					   yourself ]).
		  (CELMacro member: aName arguments: 4 expansion: [ :call |
				   (aBlock value: call)
					   filter: (call argument: 3);
					   transform: (call argument: 4);
					   yourself ]) }
]
