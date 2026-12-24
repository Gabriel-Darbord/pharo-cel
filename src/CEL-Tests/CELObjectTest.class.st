"
I test what a rule can do with the objects of a program, and that it can do nothing else.
"
Class {
	#name : 'CELObjectTest',
	#superclass : 'TestCase',
	#instVars : [
		'ada',
		'document'
	],
	#category : 'CEL-Tests-Tests',
	#package : 'CEL-Tests',
	#tag : 'Tests'
}

{ #category : 'helpers' }
CELObjectTest >> assert: aString gives: anObject [

	self assert: (self resultOf: aString) equals: anObject.
	self assert: (self resultUncheckedOf: aString) equals: anObject
]

{ #category : 'tests - reach' }
CELObjectTest >> assertNothingFrom: aString in: aBlock [
	"The rule is refused, or it gives an error that says nothing."

	| result |
	result := aBlock
		          on: CELCompilationError
		          do: [ :error | ^ self ].
	self assert: result isFailure description: [
			'{1} gave {2}' format: {
					aString.
					result } ].
	self deny: (result messageText includesSubstring: 'secret')
]

{ #category : 'tests - reach' }
CELObjectTest >> attempts [
	"What somebody could write to reach more than what was declared."

	^ #( 'user.password' 'user["password"]' 'user.password()' 'dyn(user).password' 'dyn(user)["password"]' 'user.class' 'user.setPassword("x")'
	     'user.name.asSymbol' 'user.name.size' 'user.name.asSymbol()' 'user.roles.add("admin")' 'user.roles.clear()'
	     'user.fullName' 'user.canEdit' 'user.canEdit:' 'user.perform("password")' 'user.instVarNamed("password")'
	     'user.halt()' 'user.name()' 'user.age()' 'document.delete()' 'document.wasDeleted' 'document.owner.password'
	     'password(user)' 'CELPersonExample.password' 'CELPersonExample.new()' 'type(user).new()' 'type(user).name' 'type(user).allInstances'
	     'Smalltalk' 'Smalltalk.quit()' 'Object' 'self' 'thisContext' 'super.x' 'nil' 'string(user)' 'string(type(user)) + user'
	     'user + ""' 'size(user)' 'user < user' 'bytes(user)' '{user: 1}' 'user.map(k, k)' 'user.exists(k, true)'
	     '[user].map(u, u.password)' '[user][0].password' '{"u": user}.u.password' 'dyn([user]).map(u, u.password)[0]'
	     'has(user.password)' 'has(dyn(user).password)' 'user.`password`' '.user.password' 'now.asString' 'now.printString()'
	     'timestamp(user)' 'user.manager.password' 'CELPersonExample{password: "x"}' 'CELPersonExample{}' 'int(user)' 'user == user ? user.password : 1'
	     '"".matches(user)' )
]

{ #category : 'helpers' }
CELObjectTest >> environment [

	^ CELEnvironment new
		  variable: 'user' type: CELPersonExample;
		  variable: 'document' type: 'CELDocumentExample';
		  variable: 'now' type: DateAndTime;
		  yourself
]

{ #category : 'helpers' }
CELObjectTest >> resultOf: aString [

	^ (self environment compile: aString) resultWith: self values
]

{ #category : 'helpers' }
CELObjectTest >> resultUncheckedOf: aString [

	^ (self environment compileUnchecked: aString) resultWith: self values
]

{ #category : 'running' }
CELObjectTest >> setUp [

	super setUp.
	ada := CELPersonExample named: 'Ada' age: 36.
	document := CELDocumentExample ownedBy: ada
]

{ #category : 'tests - declaring' }
CELObjectTest >> testDeclareAClassOfSomebodyElse [

	| environment |
	environment := CELEnvironment new
		               declare: Point as: 'geometry.Point' with: [ :type |
				               type
					               field: 'x' type: 'int';
					               field: 'length' type: 'double' do: [ :point | point r ];
					               field: 'height' type: 'int' selector: #y;
					               method: 'plus(geometry.Point) -> geometry.Point' do: [ :point :other | point + other ];
					               method: 'max() -> geometry.Point' selector: #max ];
		               variable: 'p' type: 'geometry.Point';
		               yourself.
	self
		assert: ((environment compile: 'p.plus(p).height + int(p.length) + p.x') valueWith: (Dictionary newFrom: { ('p' -> (3 @ 4)) }))
		equals: 16.
	self
		assert: ((environment compile: 'type(p) == geometry.Point') valueWith: (Dictionary newFrom: { ('p' -> (3 @ 4)) }))
		equals: true.
	self should: [ environment compile: 'p.y' ] raise: CELTypeError
]

{ #category : 'tests' }
CELObjectTest >> testEqualityIsIdentity [

	self assert: 'document.owner == user' gives: true.
	self assert: 'user in [document.owner]' gives: true.
	document := CELDocumentExample ownedBy: (CELPersonExample named: 'Ada' age: 36).
	self assert: 'document.owner == user' gives: false
]

{ #category : 'tests' }
CELObjectTest >> testErrorInAField [
	"The rule has an error that does not say what went wrong. The program can see it."

	| failure |
	failure := self resultOf: 'user.broken'.
	self assert: failure kind equals: #functionError.
	self assert: failure messageText equals: 'The field "broken" could not be read'.
	self assert: failure cause messageText equals: 'The password is secret'.
	self assert: 'user.broken == 1 || true' gives: true
]

{ #category : 'tests' }
CELObjectTest >> testFieldOfAnotherTypeThanDeclared [

	| failure |
	ada age: 'old'.
	failure := self resultOf: 'user.age + 1'.
	self assert: failure kind equals: #typeMismatch.
	self assert: failure messageText equals: 'age is of type "string", but was declared as "int"'
]

{ #category : 'tests' }
CELObjectTest >> testFieldThatIsNil [

	self assert: 'has(user.nickname)' gives: false.
	self assert: (self resultOf: 'user.nickname') kind equals: #noSuchField.
	self assert: 'has(user.manager)' gives: false.
	self assert: 'user.manager == null' gives: true.
	ada nickname: 'countess'.
	self assert: 'has(user.nickname) && user.nickname == "countess"' gives: true
]

{ #category : 'tests' }
CELObjectTest >> testFieldsAndMethods [

	self assert: 'user.name' gives: 'Ada Example'.
	self assert: 'user.canEdit(document)' gives: true.
	self assert: 'document.owner.age' gives: 36.
	self assert: 'user.role(1, "none")' gives: 'none'
]

{ #category : 'tests - reach' }
CELObjectTest >> testNothingElseCanBeReached [
	"Each rule runs without a check of its types too, as if somebody forgot it."

	self attempts do: [ :attempt |
			self assertNothingFrom: attempt in: [ self resultOf: attempt ].
			self assertNothingFrom: attempt in: [ self resultUncheckedOf: attempt ] ].
	self deny: document wasDeleted.
	self assertEmpty: ada roles
]

{ #category : 'tests' }
CELObjectTest >> testNumbersOfAFieldAreConverted [

	ada scores at: 'chess' put: 7.
	self assert: 'user.scores["chess"] == 7u' gives: true
]

{ #category : 'tests - reach' }
CELObjectTest >> testObjectOfAnUndeclaredClassInAField [

	| environment rule |
	environment := CELEnvironment new
		               declare: Association with: [ :type | type field: 'value' type: 'dyn' ];
		               variable: 'a' type: Association;
		               yourself.
	rule := environment compile: 'a.value.password'.
	self assert: (rule resultWith: (Dictionary newFrom: { ('a' -> (1 -> ada)) })) kind equals: #noSuchOverload
]

{ #category : 'tests' }
CELObjectTest >> testOptionalField [

	| environment rule |
	environment := self environment
		               allowsOptionals: true;
		               yourself.
	rule := environment compile: 'user.?nickname'.
	self deny: (rule resultWith: self values) isPresent.
	ada nickname: 'countess'.
	self assert: ((rule resultWith: self values) valueIfNone: [ nil ]) equals: 'countess'
]

{ #category : 'tests' }
CELObjectTest >> testResultIsTheObjectItself [

	self assert: (self resultOf: 'document.owner') identicalTo: ada
]

{ #category : 'tests' }
CELObjectTest >> testRuleOfTheReadme [

	ada roles add: 'editor'.
	self assert: 'user.age >= 18 && user.roles.exists(r, r == "editor") && now > timestamp("2020-01-01T00:00:00Z")' gives: true
]

{ #category : 'tests - subclasses' }
CELObjectTest >> testSubclassCanStandForItsSuperclass [

	| environment |
	environment := self environment
		               variable: 'boss' type: CELManagerExample;
		               function: 'greet(CELPersonExample) -> string' do: [ :person | 'Hello ' , person fullName ];
		               function: 'pay(CELManagerExample) -> bool' do: [ :manager | true ];
		               yourself.
	self
		assert:
		((environment compile: 'greet(boss)') valueWith:
			 (Dictionary newFrom: { ('boss' -> (CELManagerExample named: 'Grace' age: 60)) }))
		equals: 'Hello Grace Example'.
	self should: [ environment compile: 'pay(user)' ] raise: CELTypeError.
	self assert: ((environment compileUnchecked: 'pay(user)') resultWith: self values) kind equals: #noSuchOverload
]

{ #category : 'tests - subclasses' }
CELObjectTest >> testSubclassHasTheFieldsOfItsSuperclass [

	| environment |
	ada := (CELManagerExample named: 'Grace' age: 60)
		       budget: 1000;
		       yourself.
	self assert: 'user.name' gives: 'Grace Example'.
	self assert: 'user.canEdit(document)' gives: true.
	self assert: (self resultUncheckedOf: 'user.budget') kind equals: #noSuchField.
	environment := self environment
		               declare: CELManagerExample;
		               yourself.
	self assert: ((environment compileUnchecked: 'user.budget') valueWith: self values) equals: 1000.0.
	environment variable: 'boss' type: CELManagerExample.
	self
		assert: ((environment compile: 'boss.name + " " + string(boss.budget) + string(boss.canEdit(document))') valueWith:
				 (Dictionary newFrom: {
						  ('boss' -> ada).
						  ('document' -> document) }))
		equals: 'Grace Example 1000true'
]

{ #category : 'tests' }
CELObjectTest >> testTypesAreChecked [

	self assert: (self environment compile: 'user.roles') type printString equals: 'list<string>'.
	self assert: (self environment compile: 'document.owner') type printString equals: 'CELPersonExample'.
	self
		should: [ self environment compile: 'user.nam' ]
		raise: CELTypeError
		whoseDescriptionIncludes: 'The type "CELPersonExample" has no field "nam"'
		description: 'a wrong name is found before the rule runs'.
	self should: [ self environment compile: 'user.canEdit(user)' ] raise: CELTypeError.
	self should: [ self environment compile: 'document.canEdit(document)' ] raise: CELTypeError
]

{ #category : 'tests - declaring' }
CELObjectTest >> testWrongDeclarations [

	| environment |
	environment := CELEnvironment new.
	self should: [ environment declare: String ] raise: CELSignatureError.
	self should: [ environment declare: OrderedCollection ] raise: CELSignatureError.
	self should: [ environment declare: Point with: [ :type | type field: 'x' type: 'nothing' ] ] raise: CELSignatureError.
	self should: [ environment declare: Point with: [ :type | type field: 'x' type: 'int' selector: #+ ] ] raise: CELSignatureError.
	self
		should: [ environment declare: Point with: [ :type | type method: 'plus(int) -> int' selector: #x ] ]
		raise: CELSignatureError.
	self should: [ environment declare: Point as: 'P' with: [ :type |  ] ] raise: CELSignatureError.
	self should: [ environment variable: 'x' type: 'Point3D' ] raise: CELSignatureError.
	self
		should: [
			environment
				declare: CELManagerExample
				with: [ :type | type method: 'canEdit(CELDocumentExample) -> bool' do: [ :a :b | true ] ] ]
		raise: CELSignatureError
]

{ #category : 'helpers' }
CELObjectTest >> values [

	^ Dictionary newFrom: {
			  ('user' -> ada).
			  ('document' -> document).
			  ('now' -> DateAndTime now) }
]
