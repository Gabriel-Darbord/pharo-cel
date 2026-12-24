"
I test the regular expressions, and that no pattern takes long.
"
Class {
	#name : 'CELRegexTest',
	#superclass : 'TestCase',
	#category : 'CEL-Tests-Evaluation',
	#package : 'CEL-Tests',
	#tag : 'Evaluation'
}

{ #category : 'private' }
CELRegexTest >> assert: aPattern matches: aText as: marks [
	"The marks are the text of the first match and those of its groups."

	| match |
	match := (CELRegex on: aPattern) firstMatchIn: aText.
	self assert: ((0 to: (CELRegex on: aPattern) groupCount) collect: [ :index | match group: index ]) equals: marks.
	self assert: ((CELRegex on: aPattern) matches: aText)
]

{ #category : 'tests - matching' }
CELRegexTest >> testAllMatches [

	self assert: (((CELRegex on: 'b*') allMatchesIn: 'abc') collect: [ :match | match start ] as: Array) equals: #( 1 2 4 ).
	self assert: (((CELRegex on: '^a') allMatchesIn: 'aaa') collect: [ :match | match start ] as: Array) equals: #( 1 )
]

{ #category : 'tests' }
CELRegexTest >> testCaseIsIgnored [
	"Some characters have more than two forms: s, S and the long s (383), k, K and the sign of Kelvin (8490), the three forms of sigma (931, 962 and 963). The last ones came with newer versions of Unicode."

	#( #( 115 83 383 ) #( 107 75 8490 ) #( 963 931 962 ) #( 181 924 956 ) #( 223 7838 ) #( 4304 7312 ) ) do: [ :group |
			group do: [ :each |
					| regex |
					regex := CELRegex on: '(?i)^\x{' , (each printStringBase: 16) , '}$'.
					group do: [ :other | self assert: (regex matches: (Character value: other) asString) description: regex pattern ].
					self deny: (regex matches: 'a') ] ]
]

{ #category : 'tests' }
CELRegexTest >> testCaseIsIgnoredInSets [

	| longS |
	longS := (Character value: 383) asString.
	#( '(?i)^[a-z]$' '(?i)^\w$' '(?i)^[[:upper:]]$' '(?i)^\p{Lu}$' '^\p{Ll}$' ) do: [ :pattern |
		self assert: ((CELRegex on: pattern) matches: longS) description: pattern ].
	#( '^[a-z]$' '^\w$' '(?i)^[^s]$' '(?i)^\W$' '^\p{Lu}$' ) do: [ :pattern |
		self deny: ((CELRegex on: pattern) matches: longS) description: pattern ]
]

{ #category : 'tests - matching' }
CELRegexTest >> testCharacters [

	{
		('\d' -> '7').
		('\D' -> 'x').
		('\s' -> ' ').
		('\pL' -> 'x').
		('\p{Lu}' -> 'X').
		('[[:alpha:]]' -> 'x').
		('[^[:alpha:]]' -> '1').
		('[]a]' -> ']').
		('[a-]' -> '-').
		('\x41' -> 'A').
		('\x{1F600}' -> (Character value: 16r1F600) asString).
		('\101' -> 'A').
		('\Qa.b\E' -> 'a.b').
		('(?i)straSSE' -> 'STRAsse').
		('(?s).' -> String lf).
		('a{,2}' -> 'a{,2}') } do: [ :each | self assert: each key matches: each value as: { each value } ].
	self deny: ((CELRegex on: '.') matches: String lf).
	self deny: ((CELRegex on: 'a$') matches: 'a' , String lf)
]

{ #category : 'tests' }
CELRegexTest >> testErrorNamesTheCharacter [

	self
		should: [ CELRegex on: 'a\y' ]
		raise: CELRegexError
		whoseDescriptionIncludes: '"\y" means nothing'
		description: 'The message has the character'
]

{ #category : 'tests - matching' }
CELRegexTest >> testFirstMatch [

	self assert: '(\w+)@(\w+)' matches: 'me: ada@home' as: #( 'ada@home' 'ada' 'home' ).
	self assert: 'a|ab' matches: 'ab' as: #( 'a' ).
	self assert: '(a*)(ab)*(b*)' matches: 'abb' as: { 'abb'. 'a'. nil. 'bb' }.
	self assert: 'a+?' matches: 'aaa' as: #( 'a' ).
	self assert: '(?U)a+' matches: 'aaa' as: #( 'a' ).
	self assert: '(|a)+' matches: 'aaa' as: #( '' '' ).
	self assert: '(a|b){2,3}' matches: 'abab' as: #( 'aba' 'a' ).
	self assert: '\bfoo\b' matches: 'afoo foo' as: #( 'foo' ).
	self assert: '(?m)^b$' matches: 'a' , String lf , 'b' as: #( 'b' )
]

{ #category : 'tests - matching' }
CELRegexTest >> testManyGroups [
	"A search can keep fewer groups than there are."

	| regex search |
	regex := CELRegex on: '(a)(b)(c)(d)(e)(f)(g)(h)(i)(j)(k)(l)'.
	self assert: ((regex firstMatchIn: '_abcdefghijkl') group: 12) equals: 'l'.
	search := CELRegexSearch for: regex in: '_abcdefghijkl'.
	search groupCount: 1.
	self assert: (search matchFrom: 1) text equals: 'abcdefghijkl'.
	self assert: ((search matchFrom: 1) group: 1) equals: 'a'
]

{ #category : 'tests - limits' }
CELRegexTest >> testNoPatternIsTooLarge [

	{
		'((a{100}){100}){100}'.
		'(((x{1,1000}){1,1000}){1,1000})'.
		(String new: 100000 withAll: $a).
		(String new: 5000 withAll: $() } do: [ :pattern | self should: [ CELRegex on: pattern ] raise: CELRegexError ].
	CELRegex on: '(?:(?:(?:){1000}){1000}){1000}'
]

{ #category : 'tests - limits' }
CELRegexTest >> testPartsThatMatchNothingAreLeftOut [
	"Thousands of them in a part that is repeated thousands of times would take seconds to build."

	{
		('' -> '(?:)').
		('' -> 'a{0}').
		('' -> '(?:(?:)*){1000}').
		('ab' -> 'a(?:)b(?:a|b){0}').
		('a' -> '(?:(?:(?:a){1}){1,1})').
		('(?:ab)*' -> '(?:(?:(?:a(?:)b)))*') } do: [ :pair |
		self assert: (CELRegex on: pair value) size equals: (CELRegex on: pair key) size ].
	self assert: (CELRegex on: '(a){0}(b)') groupCount equals: 2.
	self deny: ((CELRegex on: '(?:)^b') matches: 'ab')
]

{ #category : 'tests - limits' }
CELRegexTest >> testSizeIsKnownBeforeBuilding [
	"The estimate of a cost counts the instructions without making them."

	#( '' 'abc' '()' '(?:)' 'a|b|' '(a|b)c' '^a$' '\bx' 'a*' 'a+?' 'a?' '(a*)*' '(a*)+' '(?:a|)*' '(?:){3,}' '(?:){1000}'
	   'a{0}' 'a{3}' 'a{2,}' 'a{0,}' 'a{2,5}' '(a?){0,}' '((a?){7}){3,9}' '((a{2,3}|b*)+c{4}){5}' '((a?){50}){33}' '(a{99}){90}' )
		do: [ :pattern |
				| regex |
				regex := CELRegex on: pattern.
				self assert: (CELRegexBuilder sizeFor: (CELRegexParser new parse: pattern)) equals: regex size.
				self assert: (CELRegex excessSizeOf: pattern) equals: regex excessSize ].
	#( 'a(' '(a{99}){99}' '((a{1000}){1000}){1000}' ) do: [ :pattern |
			self should: [ CELRegex on: pattern ] raise: CELRegexError.
			self assert: (CELRegex excessSizeOf: pattern) equals: 0 ]
]

{ #category : 'tests - limits' }
CELRegexTest >> testStatesAreForgotten [
	"The states of this pattern double with each number more. Only some of them are kept."

	| random text |
	random := Random seed: 42.
	text := String new: 5000 streamContents: [ :stream | 5000 timesRepeat: [ stream nextPut: ('ab' at: (random nextInteger: 2)) ] ].
	self assert: ((CELRegex on: 'a[ab]{14}c') matches: text , 'a' , (String new: 14 withAll: $b) , 'c')
]

{ #category : 'tests - limits' }
CELRegexTest >> testTimeIsLinear [
	"An engine that goes back would need more than a lifetime for each of these."

	| text |
	text := String new: 20000 withAll: $a.
	#( '(a+)+b' '(a*)*b' '(a|aa)+b' '(a|a)*b' '(.*)(.*)(.*)(.*)(.*)b' '(a?){50}a{50}b' ) do: [ :pattern |
		self should: [ self deny: ((CELRegex on: pattern) matches: text) ] notTakeMoreThan: 10 seconds ].
	self assert: ((CELRegex on: '(a+)+$') firstMatchIn: text) text size equals: 20000
]

{ #category : 'tests - errors' }
CELRegexTest >> testWrongPatterns [

	#( '(' ')' '[' '[b-a]' '*' 'a**' 'a{2}{3}' 'a{3,2}' 'a{1001}' '\1' '\8' '\' '(?z)' '(?=a)' '(?P<a' '\p{Foo}' '[[:foo:]]'
	   '\x4' '\C' '(?-)' ) do: [ :pattern | self should: [ CELRegex on: pattern ] raise: CELRegexError ]
]
