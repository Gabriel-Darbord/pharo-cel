Extension { #name : 'DateAndTime' }

{ #category : '*CEL' }
DateAndTime class >> asCELTypeIn: anEnvironment [

	^ CELType timestamp
]

{ #category : '*CEL' }
DateAndTime >> asCELValueIn: aRun [
	"I am a timestamp if my year has one to four digits."

	^ (self asSeconds between: CELTimestampFormat minimum and: CELTimestampFormat maximum)
		  ifTrue: [ self ]
		  ifFalse: [ CELFailure overflow: CELType timestamp ]
]

{ #category : '*CEL' }
DateAndTime >> celType [

	^ CELType timestamp
]
