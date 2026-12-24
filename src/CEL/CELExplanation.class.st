"
I am an evaluation that says why the rule gave its result, part by part. I keep only the parts that decided: of an `&&` that is false, the operand that is false; of an `all`, the element that failed.

```smalltalk
rule := CELEnvironment new
	        variable: 'age' type: 'int';
	        variable: 'roles' type: 'list<string>';
	        compile: 'age >= 18 && roles.exists(r, r == ""editor"")'.
explanation := rule explainWith: {
		               ('age' -> 20).
		               ('roles' -> #( 'reader' )) }.
explanation value. ""false""
explanation part parts first source. ""'roles.exists(r, r == """"editor"""")'""
```

The message `text` writes all of it:

```
age >= 18 && roles.exists(r, r == ""editor""): false
  roles.exists(r, r == ""editor""): false
    roles: [""reader""]
    r == ""editor"": false
      r: ""reader""
```
"
Class {
	#name : 'CELExplanation',
	#superclass : 'CELEvaluation',
	#instVars : [
		'part'
	],
	#category : 'CEL-Explanation',
	#package : 'CEL',
	#tag : 'Explanation'
}

{ #category : 'instance creation' }
CELExplanation class >> rule: aRule result: anObject cost: aNumber part: aPart [

	^ (self rule: aRule result: anObject cost: aNumber)
		  setPart: aPart;
		  yourself
]

{ #category : 'accessing' }
CELExplanation >> part [
	"The CELPart for the whole rule."

	^ part
]

{ #category : 'initialization' }
CELExplanation >> setPart: aPart [

	part := aPart
]

{ #category : 'accessing' }
CELExplanation >> text [
	"One line for each part, with its source and what it gave. The parts that explain it are below it."

	^ String streamContents: [ :stream | part writeOn: stream level: 0 ]
]
