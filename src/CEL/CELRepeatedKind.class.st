"
I am a list of Protobuf. Another kind is that of the elements. A list without elements is the same as nothing.
```smalltalk
schema := CELProtobufSchema new.
schema message: 'shop.Order' do: [ :order | order repeated: 'lines' type: 'string' ].
environment := CELEnvironment new schema: schema.
kind := ((environment messageNamed: 'shop.Order') fieldNamed: 'lines') kind.
kind type. ""list<string>""
(kind valueFromRule: #( 'a' 2 ) named: 'The field' in: (environment runWith: Dictionary new)) kind ""#typeMismatch""
```
Null can be in a list only where it is a value: for a `google.protobuf.Value` or an `Any`. A rule that writes null elsewhere gets a list without it, if the elements are messages, or an error.
"
Class {
	#name : 'CELRepeatedKind',
	#superclass : 'CELFieldKind',
	#instVars : [
		'element'
	],
	#category : 'CEL-Protobuf',
	#package : 'CEL',
	#tag : 'Protobuf'
}

{ #category : 'instance creation' }
CELRepeatedKind class >> of: aKind [

	^ self new setElement: aKind
]

{ #category : 'estimating' }
CELRepeatedKind >> assignmentCostOf: aShape [

	^ CELRange from: 0 to: ((element assignmentCostOf: aShape elements) + 1 * aShape size) largest
]

{ #category : 'accessing' }
CELRepeatedKind >> default [

	^ #(  )
]

{ #category : 'converting' }
CELRepeatedKind >> describe: aValue with: aDescriber [

	aDescriber writeList: aValue of: element
]

{ #category : 'testing' }
CELRepeatedKind >> hasPresence [

	^ false
]

{ #category : 'comparing' }
CELRepeatedKind >> is: aValue sameAs: anotherValue in: aRun [

	aValue size = anotherValue size ifFalse: [ ^ false ].
	aRun spend: aValue size.
	aValue with: anotherValue do: [ :each :other | (element is: each sameAs: other in: aRun) ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'testing' }
CELRepeatedKind >> isDefault: aValue [

	^ aValue isEmpty
]

{ #category : 'testing' }
CELRepeatedKind >> isDynamic [

	^ element isDynamic
]

{ #category : 'testing' }
CELRepeatedKind >> isSetInProgram: anObject named: aLabel in: aRun [
	"The elements are not looked at."

	^ anObject isCollection
		  ifTrue: [ anObject isNotEmpty ]
		  ifFalse: [ self mismatch: (aRun require: (anObject asCELValueIn: aRun)) named: aLabel ]
]

{ #category : 'converting' }
CELRepeatedKind >> jsonFor: aValue in: aRun [

	aRun spend: aValue size.
	^ aValue collect: [ :each | aRun require: (element jsonFor: each in: aRun) ]
]

{ #category : 'accessing' }
CELRepeatedKind >> messageTypes [

	^ element messageTypes
]

{ #category : 'comparing' }
CELRepeatedKind >> partsOf: anObject [

	^ anObject isCollection
		  ifTrue: [ anObject size ]
		  ifFalse: [ anObject celSize ]
]

{ #category : 'converting' }
CELRepeatedKind >> pharoValueFor: aValue in: aRun [

	aRun spend: aValue size.
	^ aValue collect: [ :each | element pharoValueFor: each in: aRun ]
]

{ #category : 'reading' }
CELRepeatedKind >> read: aValue in: aRun [

	element isDynamic ifFalse: [ ^ aValue ].
	aRun spend: aValue size.
	^ aValue collect: [ :each | aRun require: (element read: each in: aRun) ]
]

{ #category : 'converting' }
CELRepeatedKind >> requireComplete: aValue in: aRun [

	aRun spend: aValue size.
	aValue do: [ :each | element requireComplete: each in: aRun ]
]

{ #category : 'estimating' }
CELRepeatedKind >> rereadingCostOf: aShape [

	^ element isDynamic
		  ifTrue: [ aShape size orNothing ]
		  ifFalse: [ CELRange exactly: 0 ]
]

{ #category : 'initialization' }
CELRepeatedKind >> setElement: aKind [

	element := aKind.
	type := CELType listOf: aKind type
]

{ #category : 'converting' }
CELRepeatedKind >> valueFromProgram: anObject named: aLabel in: aRun [
	"A list of Protobuf holds null only where null is a value."

	| list |
	list := anObject asCELValueIn: aRun.
	list isCELValue ifFalse: [ ^ list ].
	(type accepts: list celType) ifFalse: [ ^ self mismatch: list named: aLabel ].
	aRun spend: list size.
	^ Array new: list size streamContents: [ :stream |
			  1 to: list size do: [ :index |
					  | raw value |
					  raw := list at: index.
					  (raw isNil and: [ element retainsNull not ]) ifTrue: [ ^ element mismatch: nil named: aLabel ].
					  value := element valueFromProgram: raw named: aLabel in: aRun.
					  value isCELValue ifFalse: [ ^ value ].
					  stream nextPut: value ] ]
]

{ #category : 'converting' }
CELRepeatedKind >> valueFromRule: aValue named: aLabel in: aRun [
	"An element that null leaves out is not in the list."

	(type accepts: aValue celType) ifFalse: [ ^ self mismatch: aValue named: aLabel ].
	aRun spend: aValue size.
	^ Array new: aValue size streamContents: [ :stream |
			  1 to: aValue size do: [ :index |
					  | value |
					  value := aValue celElementAt: index in: aRun.
					  value isCELValue ifTrue: [ value := element valueFromRule: value named: aLabel in: aRun ].
					  value isCELValue ifFalse: [ ^ value ].
					  value == element ifFalse: [ stream nextPut: value ] ] ]
]
