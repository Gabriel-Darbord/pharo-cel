"
I say that something is not known yet. A program gives me to a variable, or puts me in a dictionary, to see what a rule can already say without it.

```smalltalk
| rule |
rule := CELEnvironment new
	        variable: 'age' type: CELType int;
	        variable: 'country' type: CELType string;
	        compile: 'age >= 18 && country == ""FR""'.
rule resultWith: { 'age' -> 12. 'country' -> (CELUnknown named: 'country') }. ""false""
rule resultWith: { 'age' -> 20. 'country' -> (CELUnknown named: 'country') }. ""a CELUnknown(country)""
```
"
Class {
	#name : 'CELUnknown',
	#superclass : 'CELNoValue',
	#instVars : [
		'names'
	],
	#category : 'CEL-Values',
	#package : 'CEL',
	#tag : 'Values'
}

{ #category : 'instance creation' }
CELUnknown class >> named: aString [

	^ self names: { aString }
]

{ #category : 'instance creation' }
CELUnknown class >> names: aCollection [

	^ self new setNames: aCollection
]

{ #category : 'writing' }
CELUnknown >> celDescribeWith: aDescriber [

	aDescriber write: 'not known, because of ' , (', ' join: names)
]

{ #category : 'converting' }
CELUnknown >> celPharoValue [

	^ CELUnknownError new
		  names: names;
		  signal
]

{ #category : 'testing' }
CELUnknown >> isUnknown [

	^ true
]

{ #category : 'accessing' }
CELUnknown >> mergedWith: anotherUnknown [
	"Answer what is not known when both of us are needed."

	^ self class names: names , (anotherUnknown names reject: [ :name | names includes: name ])
]

{ #category : 'accessing' }
CELUnknown >> names [

	^ names
]

{ #category : 'printing' }
CELUnknown >> printOn: aStream [

	super printOn: aStream.
	aStream << '(' << (', ' join: names) << ')'
]

{ #category : 'initialization' }
CELUnknown >> setNames: aCollection [

	names := aCollection asArray
]
