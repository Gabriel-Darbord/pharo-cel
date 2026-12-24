"
I am one environment of the file `type_signatures` of the official suite. My variables, functions and types are written as texts, such as `map<string, list<int>>`. I ask that each text is read as the right type and printed in its normal form, or is refused with the right message, and I run the expressions that come with it.
"
Class {
	#name : 'CELTypeSignatureCase',
	#superclass : 'Object',
	#instVars : [
		'path',
		'json'
	],
	#category : 'CEL-Tests-Conformance',
	#package : 'CEL-Tests',
	#tag : 'Conformance'
}

{ #category : 'accessing' }
CELTypeSignatureCase class >> all [

	| json |
	json := (CELRepository fileNamed: 'conformance/type_signatures.json') readStreamDo: [ :stream | STONJSON fromStream: stream ].
	^ (json at: 'sections') flatCollect: [ :section |
			  (section at: 'tests') collect: [ :test |
					  self
						  path: ('/' join: {
									   'type_signatures'.
									   (section at: 'name').
									   (test at: 'name') })
						  json: test ] ]
]

{ #category : 'instance creation' }
CELTypeSignatureCase class >> path: aString json: aDictionary [

	^ self new setPath: aString json: aDictionary
]

{ #category : 'private' }
CELTypeSignatureCase >> environmentFrom: aDictionary [

	| environment |
	environment := (aDictionary includesKey: 'extensions')
		               ifTrue: [ CELEnvironment extended ]
		               ifFalse: [ CELEnvironment new ].
	environment container: (aDictionary at: 'container' ifAbsent: [ '' ]).
	(self listNamed: 'types' in: aDictionary) do: [ :each | environment addType: (self typeFrom: each) ].
	(self listNamed: 'variables' in: aDictionary) do: [ :each | environment variable: (each at: 'name') type: (each at: 'type') ].
	(self signaturesIn: aDictionary) do: [ :each | environment function: each do: [ :argument | argument ] ].
	^ environment
]

{ #category : 'running' }
CELTypeSignatureCase >> exportProblemsOf: anEnvironment against: aDictionary [
	"The normal forms of the types."

	| actual expected |
	expected := (self listNamed: 'variables' in: aDictionary)
		            collect: [ :each | (each at: 'name') -> (each at: 'type') ]
		            as: OrderedCollection.
	actual := expected collect: [ :each | each key -> (anEnvironment declarationNamed: each key) type printString ].
	(self signaturesIn: aDictionary) do: [ :each |
			expected add: (each copyReplaceAll: ', ' with: ',').
			actual add: (CELSignatureReader readFunction: each types: anEnvironment typeNames) printString ].
	^ (1 to: expected size) select: [ :index | (expected at: index) ~= (actual at: index) ] thenCollect: [ :index |
			  '{1} instead of {2}' format: {
					  (actual at: index) printString.
					  (expected at: index) printString } ]
]

{ #category : 'accessing' }
CELTypeSignatureCase >> expressionTests [
	"The tests on a variable that is left out are left out too."

	| missing |
	missing := ((json at: 'env') at: 'variables' ifAbsent: [ #(  ) ])
		           select: [ :each | self hasMessages: each ]
		           thenCollect: [ :each | each at: 'name' ].
	^ (self listNamed: 'expr_tests' in: json) reject: [ :each |
		  missing anySatisfy: [ :name | (each at: 'expr') includesSubstring: name ] ]
]

{ #category : 'testing' }
CELTypeSignatureCase >> hasMessages: aDictionary [

	^ (STONJSON toString: aDictionary) includesSubstring: 'TestAllTypes'
]

{ #category : 'private' }
CELTypeSignatureCase >> inputsOf: aTest [
	"A variable without a value is `null`: only variables of that type have none."

	| inputs |
	inputs := (aTest at: 'input' ifAbsent: [ nil ]) ifNil: [ Dictionary new ].
	^ inputs isEmpty
		  ifTrue: [ Dictionary with: (aTest at: 'expr') -> nil ]
		  ifFalse: [
				  inputs collect: [ :each |
						  each
							  at: 'expr'
							  ifPresent: [ :expression | CEL evaluate: expression ]
							  ifAbsent: [ CELConformanceValues valueFrom: (each at: 'value') ] ] ]
]

{ #category : 'testing' }
CELTypeSignatureCase >> isAboutYAML [
	"Whether my environment could not be read at all, because it is no correct YAML."

	^ (json includesKey: 'env') not
]

{ #category : 'private' }
CELTypeSignatureCase >> listNamed: aName in: aDictionary [
	"What needs a message of the suite is left out."

	^ (aDictionary at: aName ifAbsent: [ #(  ) ]) reject: [ :each | self hasMessages: each ]
]

{ #category : 'testing' }
CELTypeSignatureCase >> needsMessages [
	"Whether all my variables are messages that the suite defines for itself."

	^ self isAboutYAML not and: [
		  ((json at: 'env') at: 'variables' ifAbsent: [ ^ false ]) allSatisfy: [ :each | self hasMessages: each ] ]
]

{ #category : 'accessing' }
CELTypeSignatureCase >> path [
	"My file, section and name."

	^ path
]

{ #category : 'printing' }
CELTypeSignatureCase >> printOn: aStream [

	super printOn: aStream.
	aStream << '(' << path << ')'
]

{ #category : 'running' }
CELTypeSignatureCase >> problems [
	"Answer a text for each thing that is not as the suite says."

	| environment expected output |
	output := json at: 'output'.
	expected := (self listNamed: 'errors' in: output) flatCollect: [ :each | each at: 'error' ].
	environment := [ self environmentFrom: (json at: 'env') ]
		               on: CELSignatureError
		               do: [ :error |
				               ^ (expected isNotEmpty and: [ expected allSatisfy: [ :each | error messageText includesSubstring: each ] ])
					                 ifTrue: [ #(  ) ]
					                 ifFalse: [ { error messageText } ] ].
	expected ifNotEmpty: [ ^ { ('there is no error: ' , expected first) } ].
	^ (self exportProblemsOf: environment against: (output at: 'exported_env'))
	  , (self expressionTests flatCollect: [ :each | self problemsOf: each in: environment ])
]

{ #category : 'running' }
CELTypeSignatureCase >> problemsOf: aTest in: anEnvironment [

	| rule run value |
	rule := [ anEnvironment compile: (aTest at: 'expr') ]
		        on: CELCompilationError
		        do: [ :error | ^ { error messageText } ].
	aTest at: 'deduced_type' ifPresent: [ :deduced |
			| type |
			type := CELConformanceValues typeFrom: deduced.
			rule type printString = type printString ifFalse: [
					^ { ('{1} has the type {2}' format: {
							   rule source.
							   rule type }) } ] ].
	(aTest at: 'output' ifAbsent: [ Dictionary new ]) at: 'result_value' ifPresent: [ :expected |
			run := anEnvironment runWith: (self inputsOf: aTest).
			value := rule celValueIn: run.
			(value isCELValue and: [ CELConformanceValues is: value sameAs: (CELConformanceValues valueFrom: expected) in: run ]) ifFalse: [
					^ { ('{1} gives {2}' format: {
							   rule source.
							   value printString }) } ] ].
	^ #(  )
]

{ #category : 'initialization' }
CELTypeSignatureCase >> setPath: aString json: aDictionary [

	path := aString.
	json := aDictionary
]

{ #category : 'private' }
CELTypeSignatureCase >> signaturesIn: aDictionary [

	^ (self listNamed: 'functions' in: aDictionary) flatCollect: [ :function |
		  (function at: 'overloads') collect: [ :each | (each at: 'signature') , ' -> ' , (each at: 'return') ] ]
]

{ #category : 'private' }
CELTypeSignatureCase >> typeFrom: aDictionary [

	| parameters |
	parameters := (self listNamed: 'params' in: aDictionary)
		              collect: [ :each | CELType parameter: (each withoutPrefix: '~') ]
		              as: Array.
	^ CELType named: (aDictionary at: 'name') parameters: parameters
]
