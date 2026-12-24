"
I test how doubles are read from a text and written to one.
"
Class {
	#name : 'CELDoubleFormatTest',
	#superclass : 'TestCase',
	#category : 'CEL-Tests-Syntax',
	#package : 'CEL-Tests',
	#tag : 'Syntax'
}

{ #category : 'tests' }
CELDoubleFormatTest >> testReadLargeExponentsQuickly [

	self assert: (CELDoubleFormat read: '1e99999999999999') equals: Float infinity.
	self assert: (CELDoubleFormat read: '1e-99999999999999') equals: 0.0.
	self assert: (CELDoubleFormat read: '0e99999999999999') equals: 0.0
]

{ #category : 'tests' }
CELDoubleFormatTest >> testReadRoundsToTheNearestEven [

	self assert: (CELDoubleFormat read: '9007199254740993') equals: 9007199254740992.0.
	self assert: (CELDoubleFormat read: '9007199254740993' , (String new: 900 withAll: $0) , 'e-900') equals: 9007199254740992.0.
	self assert: (CELDoubleFormat read: '9007199254740993' , (String new: 900 withAll: $0) , '1e-901') equals: 9007199254740994.0
]

{ #category : 'tests' }
CELDoubleFormatTest >> testReadSomethingElse [

	#( '' '.' 'e5' '1e' '1.5x' '--1' '1 ' 'ten' 'infinit' ) do: [ :text |
		self assert: (CELDoubleFormat read: text) isNil description: text ]
]

{ #category : 'tests' }
CELDoubleFormatTest >> testReadWhatWasWritten [

	| random |
	random := Random seed: 60.
	1000 timesRepeat: [
			| double |
			double := Float fromIEEE64Bit: (random nextInteger: 1 << 64) - 1.
			double isNaN ifFalse: [ self assert: (CELDoubleFormat read: (CELDoubleFormat textOf: double)) equals: double ] ]
]

{ #category : 'tests' }
CELDoubleFormatTest >> testWriteLikeGo [

	#( 1.0e5 '100000' 1.0e6 '1e+06' 1234567.5 '1.2345675e+06' 0.0001 '0.0001' 0.00001 '1e-05' 0.1 '0.1' -1.5 '-1.5' 1.0e100 '1e+100'
	   0.0 '0' ) pairsDo: [ :double :text | self assert: (CELDoubleFormat textOf: double asFloat) equals: text ]
]

{ #category : 'tests' }
CELDoubleFormatTest >> testWriteSpecialValues [

	self assert: (CELDoubleFormat textOf: Float infinity) equals: '+Inf'.
	self assert: (CELDoubleFormat textOf: Float infinity negated) equals: '-Inf'.
	self assert: (CELDoubleFormat textOf: Float nan) equals: 'NaN'.
	self assert: (CELDoubleFormat textOf: 0.0 negated) equals: '-0'
]
