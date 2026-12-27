"
I am the official suite of tests, from the directory `conformance` of the repository. I read a file when it is first needed.

```smalltalk
| suite |
suite := CELConformanceSuite new.
(suite casesOf: 'lists') size.
(suite failuresOf: 'lists') ""#()""
```

`exceptions` is the list of the tests that do not pass, each with its reason.
"
Class {
	#name : 'CELConformanceSuite',
	#superclass : 'Object',
	#instVars : [
		'cases'
	],
	#category : 'CEL-Tests-Conformance',
	#package : 'CEL-Tests',
	#tag : 'Conformance'
}

{ #category : 'accessing' }
CELConformanceSuite >> allCases [

	^ self fileNames flatCollect: [ :each | self casesOf: each ]
]

{ #category : 'accessing' }
CELConformanceSuite >> casesOf: aFileName [

	^ cases at: aFileName ifAbsentPut: [ self readCasesOf: aFileName ]
]

{ #category : 'accessing' }
CELConformanceSuite >> exceptions [
	"The paths of the tests that do not pass, each with its reason."

	^ Dictionary new
]

{ #category : 'running' }
CELConformanceSuite >> failuresOf: aFileName [
	"Answer an association with the test and its problem for each test that should pass and does not."

	^ ((self casesOf: aFileName) reject: [ :case | self isException: case ])
		  collect: [ :case | case -> case problem ]
		  thenSelect: [ :each | each value isNotNil ]
]

{ #category : 'accessing' }
CELConformanceSuite >> fileNames [
	"The file `type_signatures` has another form. See CELTypeSignaturesTest."

	^ ((CELRepository directory / 'conformance' filesMatching: '*.json') collect: [ :file | file basenameWithoutExtension ]) reject: [
		  :name | name = 'type_signatures' ]
]

{ #category : 'initialization' }
CELConformanceSuite >> initialize [

	super initialize.
	cases := Dictionary new
]

{ #category : 'testing' }
CELConformanceSuite >> isException: aCase [

	^ self exceptions includesKey: aCase path
]

{ #category : 'private' }
CELConformanceSuite >> readCasesOf: aFileName [

	| json |
	json := (CELRepository fileNamed: 'conformance/' , aFileName , '.json') readStreamDo: [ :stream | STONJSON fromStream: stream ].
	^ (json at: 'section' ifAbsent: [ #(  ) ]) flatCollect: [ :section |
			  (section at: 'test') collect: [ :test |
					  CELConformanceCase
						  path: ('/' join: {
									   aFileName.
									   (section at: 'name').
									   (test at: 'name') })
						  json: test ] ]
]
