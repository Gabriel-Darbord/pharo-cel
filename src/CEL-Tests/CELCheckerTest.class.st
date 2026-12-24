"
I test the types that rules get, and the errors for those that cannot work. See CELChecker.
"
Class {
	#name : 'CELCheckerTest',
	#superclass : 'TestCase',
	#instVars : [
		'environment'
	],
	#category : 'CEL-Tests-Checking',
	#package : 'CEL-Tests',
	#tag : 'Checking'
}

{ #category : 'private' }
CELCheckerTest >> assert: aText failsWith: aProblem at: aColumn [

	self should: [ environment compile: aText ] raise: CELTypeError withExceptionDo: [ :error |
			self assert: error problem equals: aProblem.
			self assert: error column equals: aColumn ]
]

{ #category : 'private' }
CELCheckerTest >> assert: aText hasType: aName [

	self assert: (environment compile: aText) type printString equals: aName
]

{ #category : 'running' }
CELCheckerTest >> setUp [

	super setUp.
	environment := CELEnvironment new
		               variable: 'd' type: CELType dyn;
		               variable: 'i' type: 'int';
		               variable: 'w' type: 'int_wrapper';
		               variable: 't' type: 'timestamp';
		               variable: 'm' type: 'map<string, list<int>>';
		               variable: 'a.b' type: 'string';
		               yourself
]

{ #category : 'tests - types' }
CELCheckerTest >> testCommonTypes [
	"A literal can mix its parts. The two sides of `?:` must go together."

	#( '[1, null]' 'list<dyn>' '[w, 1]' 'list<int_wrapper>' '[1, w]' 'list<int_wrapper>' '[t, null]' 'list<timestamp>'
	   '[1, 2u]' 'list<dyn>' '[1, d]' 'list<dyn>' '[[], [1]]' 'list<list<int>>' '[[1], [""]]' 'list<dyn>' '{1: 1, "a": 1}'
	   'map<dyn,int>' '{}' 'map<dyn,dyn>' '[int, string]' 'list<type>' 'true ? w : 1' 'int_wrapper' 'true ? [] : [1]'
	   'list<int>' 'true ? d : 1' 'dyn' ) pairsDo: [ :text :type | self assert: text hasType: type ]
]

{ #category : 'tests - names' }
CELCheckerTest >> testDotGoesAroundLocalNames [

	self assert: '[""].map(i, i)' hasType: 'list<string>'.
	self assert: '[""].map(i, .i)' hasType: 'list<int>'
]

{ #category : 'tests - types' }
CELCheckerTest >> testElementsAreLearnedLater [
	"Nothing is known of the elements of `[]` until they are used."

	self assert: '[].map(x, x + 1 > 2 ? x : x)' hasType: 'list<int>'.
	self assert: '[].map(x, x + x)' hasType: 'list<dyn>'.
	self assert: '[].filter(x, x == 1 && x == "a")' failsWith: '"==" cannot be applied to (int, string)' at: 26
]

{ #category : 'tests - errors' }
CELCheckerTest >> testErrorInMacroNamesNoVariableOutsideOfIt [

	self assert: '[1].all(e, e > 0) && e > 0' failsWith: '"e" is not declared' at: 22
]

{ #category : 'tests - errors' }
CELCheckerTest >> testErrors [

	self assert: 'i + "a"' failsWith: '"+" cannot be applied to (int, string)' at: 3.
	self assert: '1 + 1.0' failsWith: '"+" cannot be applied to (int, double)' at: 3.
	self assert: 'i.size()' failsWith: '"size" cannot be applied to (int)' at: 2.
	self assert: 'm[1]' failsWith: '"[]" cannot be applied to (map<string,list<int>>, int)' at: 2.
	self assert: 'x == 1' failsWith: '"x" is not declared' at: 1.
	self assert: 'a.c' failsWith: '"a" is not declared' at: 1.
	self assert: 'f(1)' failsWith: '"f" is not declared' at: 1.
	self assert: 'i.x' failsWith: 'A value of type "int" has no fields' at: 2.
	self assert: 'has(i.x)' failsWith: 'A value of type "int" has no fields' at: 6.
	self assert: 'i && true' failsWith: 'This is of type "int", but must be of type "bool"' at: 1.
	self assert: 'i ? 1 : 2' failsWith: 'This is of type "int", but must be of type "bool"' at: 1.
	self assert: 'true ? 1 : ""' failsWith: 'Both values must have the same type, and not "int" and "string"' at: 12.
	self assert: 'i.all(x, true)' failsWith: 'A macro needs a list or a map, and not "int"' at: 1.
	self assert: 'm.x.exists(x, x)' failsWith: 'This is of type "int", but must be of type "bool"' at: 15
]

{ #category : 'tests - names' }
CELCheckerTest >> testTreeKnowsWhatNamesStandFor [

	| node |
	node := environment parse: 'a.b.size() + m.x[0]'.
	(CELChecker for: environment source: '') check: node.
	self assert: node arguments first target reference name equals: 'a.b'.
	self assert: (node overloads collect: [ :each | each printString ]) equals: #( '_+_(int,int) -> int' )
]

{ #category : 'tests - limits' }
CELCheckerTest >> testTypesCannotGrowWithoutEnd [
	"Each variable has a type twice as large as the one before it. The second rule hides that in types which are not known at first."

	| text |
	text := String streamContents: [ :stream |
			        stream << '[1].map(x1, '.
			        2 to: 30 do: [ :index |
			        stream << ('[{xN: xN}].map(x' copyReplaceAll: 'N' with: (index - 1) printString) << index printString << ', ' ].
			        stream << 'x30' << (String new: 30 withAll: $)) ].
	self should: [ environment compile: text ] raise: CELTypeError.
	text := String streamContents: [ :stream |
			        1 to: 40 do: [ :index | stream << '[].all(x' << index printString << ', ' ].
			        1 to: 39 do: [ :index |
			        stream << ('{xN: xN} == x' copyReplaceAll: 'N' with: (index + 1) printString) << index printString << ' && ' ].
			        stream << 'x1 == x1' << (String new: 40 withAll: $)) ].
	self should: [ self should: [ environment compile: text ] raise: CELTypeError ] notTakeMoreThan: 10 seconds
]

{ #category : 'tests - types' }
CELCheckerTest >> testTypesOfMacros [

	#( 'm.map(k, k)' 'list<string>' 'm.x.filter(e, e > 1)' 'list<int>' 'm.x.map(e, e > 1, [e])' 'list<list<int>>' 'm.all(k, k == "")'
	   'bool' 'has(m.x)' 'bool' 'd.map(e, e)' 'list<dyn>' '[].map(e, e)' 'list<dyn>' ) pairsDo: [ :text :type |
		self assert: text hasType: type ]
]

{ #category : 'tests - types' }
CELCheckerTest >> testTypesOfValues [

	#( '1u' 'uint' 'b""' 'bytes' 'null' 'null' 't - t' 'duration' 'm.x' 'list<int>' 'm["x"][0]' 'int' 'a.b' 'string' 'type(i)'
	   'type<int>' 'd' 'dyn' 'd.x[1]' 'dyn' 'd == 1' 'bool' 'd + 1' 'int' 'd + d' 'dyn' 'w + 1' 'int' 'size(d)' 'int' ) pairsDo: [
		:text
		:type | self assert: text hasType: type ]
]
