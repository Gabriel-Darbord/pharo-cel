"
I read an expression and answer its syntax tree. I follow the grammar of the CEL specification, with the syntax for optional values (`a.?b`, `a[?b]`, `[?a]`, `{?a: b}`) and names between backticks (`a.`b-c``).

```smalltalk
(CELParser parse: 'user.age >= 18 && ""editor"" in user.roles') operands first function. ""'_>=_'""
```

I expand macros while I read, because their arguments are not ordinary expressions. I have two limits against texts that are made to be expensive. A text can have #maximumSize characters, and a tree can be #maximumDepth nodes deep. A chain of `&&` or of `||` counts as one node, whatever its length. A chain of `+` does not.
"
Class {
	#name : 'CELParser',
	#superclass : 'Object',
	#instVars : [
		'scanner',
		'token',
		'macros',
		'maximumSize',
		'maximumDepth',
		'allowsOptionals',
		'nesting'
	],
	#category : 'CEL-Syntax',
	#package : 'CEL',
	#tag : 'Syntax'
}

{ #category : 'accessing' }
CELParser class >> defaultMaximumDepth [

	^ 250
]

{ #category : 'accessing' }
CELParser class >> defaultMaximumSize [

	^ 100000
]

{ #category : 'parsing' }
CELParser class >> parse: aString [
	"Answer the syntax tree of the expression, or signal a CELSyntaxError."

	^ self new parse: aString
]

{ #category : 'accessing' }
CELParser class >> reservedWords [
	"Words that are no names, so that CEL can be a part of another language."

	^ #( 'as' 'break' 'const' 'continue' 'else' 'for' 'function' 'if' 'import' 'let' 'loop' 'package' 'namespace' 'return' 'var'
	     'void' 'while' )
]

{ #category : 'private - tokens' }
CELParser >> accept: aSign [
	"If this sign comes next, go over it and answer true."

	(token is: aSign) ifFalse: [ ^ false ].
	self advance.
	^ true
]

{ #category : 'private - tokens' }
CELParser >> acceptQuestionMark [

	(token is: '?') ifFalse: [ ^ false ].
	allowsOptionals ifFalse: [ self signal: 'Optional values are not enabled here' at: token start expected: nil ].
	self advance.
	^ true
]

{ #category : 'private - tokens' }
CELParser >> advance [

	token := scanner next
]

{ #category : 'accessing' }
CELParser >> allowsOptionals: aBoolean [
	"Whether the text can use the question mark for optional fields, elements and entries."

	allowsOptionals := aBoolean
]

{ #category : 'private - building' }
CELParser >> call: aFunction target: aNode arguments: nodes at: anInteger [

	| call |
	call := self
		        node: (CELCallNode new
				         function: aFunction;
				         target: aNode;
				         arguments: nodes;
				         yourself)
		        at: anInteger.
	(macros at: aFunction ifAbsent: [ ^ call ])
		detect: [ :macro | macro matches: call ]
		ifFound: [ :macro | ^ self node: (macro expand: call in: self) at: anInteger ].
	^ call
]

{ #category : 'private - building' }
CELParser >> checkedInteger: anInteger [

	(anInteger between: -16r8000000000000000 and: 16r7FFFFFFFFFFFFFFF) ifFalse: [
		self signal: 'The number does not fit in an integer of 64 bits' at: token start expected: nil ].
	^ anInteger
]

{ #category : 'private - tokens' }
CELParser >> expect: aSign [

	(self accept: aSign) ifFalse: [ self signalExpected: '"' , aSign , '"' ]
]

{ #category : 'initialization' }
CELParser >> initialize [

	super initialize.
	maximumSize := self class defaultMaximumSize.
	maximumDepth := self class defaultMaximumDepth.
	allowsOptionals := true.
	self macros: CELMacro standard
]

{ #category : 'private - building' }
CELParser >> literal: anObject at: anInteger [

	^ self
		  node: (CELLiteralNode new
				   value: anObject;
				   yourself)
		  at: anInteger
]

{ #category : 'accessing' }
CELParser >> macros: aCollection [

	macros := aCollection groupedBy: [ :macro | macro name ]
]

{ #category : 'accessing' }
CELParser >> maximumDepth: anInteger [

	maximumDepth := anInteger
]

{ #category : 'accessing' }
CELParser >> maximumSize: anInteger [

	maximumSize := anInteger
]

{ #category : 'private - building' }
CELParser >> node: aNode at: anInteger [
	"Every node of the tree passes here, so that no tree gets too deep for the steps that follow."

	aNode position: anInteger.
	aNode depth > maximumDepth ifTrue: [ self signalTooDeepAt: anInteger ].
	^ aNode
]

{ #category : 'private - building' }
CELParser >> operator: aFunction arguments: nodes at: anInteger [

	^ self
		  node: (CELOperatorNode new
				   function: aFunction;
				   arguments: nodes;
				   yourself)
		  at: anInteger
]

{ #category : 'parsing' }
CELParser >> parse: aString [
	"Answer the syntax tree of the expression, or signal a CELSyntaxError."

	| node |
	scanner := CELScanner on: aString.
	aString size > maximumSize ifTrue: [
			scanner
				signal: ('The expression has {1} characters, and {2} are allowed' format: {
							 aString size.
							 maximumSize })
				at: maximumSize + 1 ].
	nesting := 0.
	self advance.
	node := self parseExpression.
	token kind == #end ifFalse: [ self signalExpected: 'an operator or the end' ].
	^ node
]

{ #category : 'parsing - grammar' }
CELParser >> parseAbsoluteNameAt: anInteger [

	token isIdentifier ifFalse: [ self signalExpected: 'a name' ].
	^ self parseName: '.' , token text at: anInteger
]

{ #category : 'parsing - grammar' }
CELParser >> parseArguments [
	"The opening parenthesis is already read. No comma is allowed after the last argument."

	| arguments |
	(self accept: ')') ifTrue: [ ^ #(  ) ].
	arguments := OrderedCollection with: self parseExpression.
	[ self accept: ',' ] whileTrue: [ arguments add: self parseExpression ].
	(self accept: ')') ifFalse: [ self signalExpected: '"," or ")"' ].
	^ arguments asArray
]

{ #category : 'parsing - grammar' }
CELParser >> parseBinary: aPrecedence [
	"Read operators that bind at least so strongly. All of them group from the left."

	| left function precedence start |
	left := self parseUnary.
	[
		token kind == #operator and: [
				(function := CELOperatorNode binaryFunctionFor: token text) isNotNil and: [
					(precedence := (CELOperatorNode operators at: function) second) >= aPrecedence ] ] ] whileTrue: [
			start := token start.
			self advance.
			left := self
				        operator: function
				        arguments: {
						        left.
						        (self parseBinary: precedence + 1) }
				        at: start ].
	^ left
]

{ #category : 'parsing - grammar' }
CELParser >> parseEntries: aKeyBlock [

	| entries |
	entries := OrderedCollection new.
	self parseUntil: '}' do: [
			| entry |
			entry := CELEntry new.
			entry
				isOptional: self acceptQuestionMark;
				position: token start;
				key: aKeyBlock value.
			self expect: ':'.
			entry value: self parseExpression.
			entries add: entry ].
	^ entries asArray
]

{ #category : 'parsing - grammar' }
CELParser >> parseExpression [

	| start condition trueNode |
	start := token start.
	nesting := nesting + 1.
	nesting > maximumDepth ifTrue: [ self signalTooDeepAt: start ].
	condition := self parseLogic: '||' operands: [ self parseLogic: '&&' operands: [ self parseBinary: 4 ] ].
	(self accept: '?') ifTrue: [
			trueNode := self parseLogic: '||' operands: [ self parseLogic: '&&' operands: [ self parseBinary: 4 ] ].
			self expect: ':'.
			condition := self
				             node: (CELConditionalNode new
						              condition: condition;
						              trueNode: trueNode;
						              falseNode: self parseExpression;
						              yourself)
				             at: start ].
	nesting := nesting - 1.
	^ condition
]

{ #category : 'parsing - grammar' }
CELParser >> parseFieldName [

	| name |
	(token isIdentifier or: [ token kind == #quotedIdentifier ]) ifFalse: [ self signalExpected: 'the name of a field' ].
	name := token value.
	self advance.
	^ name
]

{ #category : 'parsing - grammar' }
CELParser >> parseIndexFrom: aNode at: anInteger [

	| function index |
	function := self acceptQuestionMark
		            ifTrue: [ '_[?_]' ]
		            ifFalse: [ '_[_]' ].
	index := self parseExpression.
	self expect: ']'.
	^ self
		  node: (CELIndexNode new
				   function: function;
				   arguments: {
						   aNode.
						   index };
				   yourself)
		  at: anInteger
]

{ #category : 'parsing - grammar' }
CELParser >> parseListAt: anInteger [

	| elements optionalIndexes |
	elements := OrderedCollection new.
	optionalIndexes := OrderedCollection new.
	self parseUntil: ']' do: [
			self acceptQuestionMark ifTrue: [ optionalIndexes add: elements size + 1 ].
			elements add: self parseExpression ].
	^ self
		  node: (CELListNode new
				   elements: elements asArray;
				   optionalIndexes: optionalIndexes asArray;
				   yourself)
		  at: anInteger
]

{ #category : 'parsing - grammar' }
CELParser >> parseLiteral [

	| value start |
	start := token start.
	value := token value.
	token kind == #integer ifTrue: [ self checkedInteger: value ].
	token kind == #unsigned ifTrue: [
			(CELUnsigned includes: value) ifFalse: [
				self signal: 'The number does not fit in an integer of 64 bits without sign' at: start expected: nil ].
			value := CELUnsigned value: value ].
	(#( #integer #unsigned #literal ) includes: token kind) ifFalse: [ self signalExpected: 'an expression' ].
	self advance.
	^ self literal: value at: start
]

{ #category : 'parsing - grammar' }
CELParser >> parseLogic: anOperator operands: aBlock [

	| start operands |
	start := token start.
	operands := OrderedCollection with: aBlock value.
	[ self accept: anOperator ] whileTrue: [ operands add: aBlock value ].
	^ operands size = 1
		  ifTrue: [ operands first ]
		  ifFalse: [
				  self
					  node: (CELLogicNode new
							   operator: anOperator;
							   operands: operands asArray;
							   yourself)
					  at: start ]
]

{ #category : 'parsing - grammar' }
CELParser >> parseMapAt: anInteger [

	^ self
		  node: (CELMapNode new
				   entries: (self parseEntries: [ self parseExpression ]);
				   yourself)
		  at: anInteger
]

{ #category : 'parsing - grammar' }
CELParser >> parseMember: aNode [
	"Read all that follows a value and belongs to it: fields, calls and elements."

	| node start |
	node := aNode.
	[
		start := token start.
		(self accept: '.')
			ifTrue: [
					node := self parseSelectionFrom: node at: start.
					true ]
			ifFalse: [
					(self accept: '[') and: [
							node := self parseIndexFrom: node at: start.
							true ] ] ] whileTrue.
	^ node
]

{ #category : 'parsing - grammar' }
CELParser >> parseName: aName at: anInteger [
	"Read a name, and what can only follow a name: the arguments of a function, or the fields of a message."

	| node |
	(self class reservedWords includes: token text) ifTrue: [
		self signal: ('"{1}" is a reserved word' format: { token text }) at: token start expected: 'another name' ].
	self advance.
	(self accept: '(') ifTrue: [
			^ self
				  call: aName
				  target: nil
				  arguments: self parseArguments
				  at: anInteger ].
	node := self
		        node: (CELIdentifierNode new
				         name: aName;
				         yourself)
		        at: anInteger.
	^ self parseQualifiedNameFrom: node
]

{ #category : 'parsing - grammar' }
CELParser >> parseNameAt: anInteger [

	^ self parseName: token text at: anInteger
]

{ #category : 'parsing - grammar' }
CELParser >> parseNegativeNumberAt: anInteger [
	"The smallest integer has no positive counterpart, so the sign is a part of the number."

	| value |
	value := token value isFloat
		         ifTrue: [ token value negated ]
		         ifFalse: [ self checkedInteger: token value negated ].
	self advance.
	^ self literal: value at: anInteger
]

{ #category : 'parsing - grammar' }
CELParser >> parseParentheses [

	| node |
	node := self parseExpression.
	self expect: ')'.
	^ node
]

{ #category : 'parsing - grammar' }
CELParser >> parsePrimary [

	| start |
	start := token start.
	token isIdentifier ifTrue: [ ^ self parseNameAt: start ].
	token kind == #operator ifFalse: [ ^ self parseLiteral ].
	(self accept: '(') ifTrue: [ ^ self parseParentheses ].
	(self accept: '[') ifTrue: [ ^ self parseListAt: start ].
	(self accept: '{') ifTrue: [ ^ self parseMapAt: start ].
	(self accept: '.') ifTrue: [ ^ self parseAbsoluteNameAt: start ].
	(self accept: 'true') ifTrue: [ ^ self literal: true at: start ].
	(self accept: 'false') ifTrue: [ ^ self literal: false at: start ].
	(self accept: 'null') ifTrue: [ ^ self literal: nil at: start ].
	self signalExpected: 'an expression'
]

{ #category : 'parsing - grammar' }
CELParser >> parseQualifiedNameFrom: aNode [
	"As long as only names and dots follow, a brace opens a message."

	| node start |
	node := aNode.
	[ token is: '.' ] whileTrue: [
			start := token start.
			self advance.
			node := self parseSelectionFrom: node at: start.
			(node isFieldSelection and: [ node qualifiedName isNotNil ]) ifFalse: [ ^ node ] ].
	(self accept: '{') ifFalse: [ ^ node ].
	^ self
		  node: (CELStructNode new
				   typeName: node qualifiedName;
				   entries: (self parseEntries: [ self parseFieldName ]);
				   yourself)
		  at: aNode position
]

{ #category : 'parsing - grammar' }
CELParser >> parseSelectionFrom: aNode at: anInteger [

	| isOptional name isQuoted |
	isOptional := self acceptQuestionMark.
	isQuoted := token kind == #quotedIdentifier.
	(isQuoted or: [ token isIdentifier ]) ifFalse: [ self signalExpected: 'the name of a field' ].
	name := token value.
	self advance.
	(isQuoted not and: [ isOptional not and: [ self accept: '(' ] ]) ifTrue: [
			^ self
				  call: name
				  target: aNode
				  arguments: self parseArguments
				  at: anInteger ].
	^ self
		  node: (CELSelectNode new
				   operand: aNode;
				   field: name;
				   isOptional: isOptional;
				   yourself)
		  at: anInteger
]

{ #category : 'parsing - grammar' }
CELParser >> parseUnary [
	"The grammar has chains of one sign, but no chain that mixes the two."

	| function starts node |
	function := (token is: '!')
		            ifTrue: [ '!_' ]
		            ifFalse: [
				            (token is: '-') ifFalse: [ ^ self parseMember: self parsePrimary ].
				            '-_' ].
	starts := OrderedCollection new.
	[ token is: (function first: 1) ] whileTrue: [
			starts add: token start.
			self advance ].
	node := (function = '-_' and: [ token isNegatable ])
		        ifTrue: [ self parseNegativeNumberAt: starts removeLast ]
		        ifFalse: [ self parsePrimary ].
	node := self parseMember: node.
	starts reverseDo: [ :start | node := self operator: function arguments: { node } at: start ].
	^ node
]

{ #category : 'parsing - grammar' }
CELParser >> parseUntil: aSign do: aBlock [
	"Read things with commas between them. One comma more can follow the last one, and even stand alone."

	(self accept: ',') ifTrue: [ ^ self expect: aSign ].
	[
		(self accept: aSign) ifTrue: [ ^ self ].
		aBlock value.
		self accept: ',' ] whileTrue.
	(self accept: aSign) ifFalse: [ self signalExpected: ('"," or "{1}"' format: { aSign }) ]
]

{ #category : 'signalling' }
CELParser >> signal: aProblem at: aPosition expected: anExpectation [

	^ scanner signal: aProblem at: aPosition expected: anExpectation
]

{ #category : 'signalling' }
CELParser >> signalExpected: aDescription [

	self
		signal: ('Found {1}, but expected {2}' format: {
					 token description.
					 aDescription })
		at: token start
		expected: aDescription
]

{ #category : 'private - building' }
CELParser >> signalTooDeepAt: anInteger [

	self signal: ('The expression is nested more than {1} levels deep' format: { maximumDepth }) at: anInteger expected: nil
]
