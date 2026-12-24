Extension { #name : 'SequenceableCollection' }

{ #category : '*CEL' }
SequenceableCollection class >> asCELTypeIn: anEnvironment [

	^ CELType list
]

{ #category : '*CEL' }
SequenceableCollection >> asCELValueIn: aRun [
	"I am a list. My elements become values of CEL when a rule reads them."

	^ self
]

{ #category : '*CEL' }
SequenceableCollection >> celDescribeWith: aDescriber [

	aDescriber writeList: self
]

{ #category : '*CEL' }
SequenceableCollection >> celElementAt: anInteger in: aRun [

	^ (self at: anInteger) asCELValueIn: aRun
]

{ #category : '*CEL' }
SequenceableCollection >> celEquals: aValue in: aRun [

	(aValue celType == CELType list and: [ aValue size = self size ]) ifFalse: [ ^ false ].
	1 to: self size do: [ :index |
			aRun spend: 1.
			((aRun require: (self celElementAt: index in: aRun)) celEquals: (aRun require: (aValue celElementAt: index in: aRun)) in: aRun)
				ifFalse: [ ^ false ] ].
	^ true
]

{ #category : '*CEL' }
SequenceableCollection >> celFirstOf: elements at: anInteger in: aRun [
	"The first variable of a macro with two variables: an index, counted from 0."

	^ anInteger - 1
]

{ #category : '*CEL' }
SequenceableCollection >> celIsZero [

	^ self isEmpty
]

{ #category : '*CEL' }
SequenceableCollection >> celJSONIn: aRun [

	aRun spend: self size.
	^ Array new: self size streamContents: [ :stream |
			  1 to: self size do: [ :index |
					  | element |
					  element := self celElementAt: index in: aRun.
					  element isCELValue ifTrue: [ element := element celJSONIn: aRun ].
					  element isCELValue ifFalse: [ ^ element ].
					  stream nextPut: element ] ]
]

{ #category : '*CEL' }
SequenceableCollection >> celPrintOn: aStream [

	aStream << '['.
	self do: [ :each | each celPrintOn: aStream ] separatedBy: [ aStream << ', ' ].
	aStream << ']'
]

{ #category : '*CEL' }
SequenceableCollection >> celRangeIn: aRun [

	^ self
]

{ #category : '*CEL' }
SequenceableCollection >> celSecondOf: elements at: anInteger in: aRun [

	^ self celElementAt: anInteger in: aRun
]

{ #category : '*CEL' }
SequenceableCollection >> celSize [

	^ self size
]

{ #category : '*CEL' }
SequenceableCollection >> celType [

	^ CELType list
]

{ #category : '*CEL' }
SequenceableCollection >> celWriteWith: aFormatter [

	aFormatter writeList: self
]
