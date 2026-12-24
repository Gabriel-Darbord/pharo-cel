Extension { #name : 'DateAndTime' }

{ #category : '*CEL' }
DateAndTime class >> asCELTypeIn: anEnvironment [

	^ CELType timestamp
]

{ #category : '*CEL' }
DateAndTime >> asCELValueIn: aRun [
	"I am a timestamp if my year has one to four digits."

	^ (self asUnixTime between: CELTimestampFormat minimum and: CELTimestampFormat maximum)
		  ifTrue: [ self ]
		  ifFalse: [ CELFailure overflow: CELType timestamp ]
]

{ #category : '*CEL' }
DateAndTime >> celDescribeWith: aDescriber [

	aDescriber write: (CELTimestampFormat textOf: self)
]

{ #category : '*CEL' }
DateAndTime >> celIsZero [

	^ self = (DateAndTime year: 1 month: 1 day: 1 hour: 0 minute: 0 second: 0 offset: Duration zero)
]

{ #category : '*CEL' }
DateAndTime >> celJSONIn: aRun [

	^ CELTimestampFormat textOf: self
]

{ #category : '*CEL' }
DateAndTime >> celType [

	^ CELType timestamp
]

{ #category : '*CEL' }
DateAndTime >> celWriteWith: aFormatter [

	aFormatter write: (CELTimestampFormat textOf: self)
]
