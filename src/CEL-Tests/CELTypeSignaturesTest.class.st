"
I run the file `type_signatures` of the official suite.
"
Class {
	#name : 'CELTypeSignaturesTest',
	#superclass : 'TestCase',
	#category : 'CEL-Tests-Conformance',
	#package : 'CEL-Tests',
	#tag : 'Conformance'
}

{ #category : 'tests' }
CELTypeSignaturesTest >> testOneCaseIsAboutYAML [
	"The same key twice in a mapping is a mistake of YAML, and the library reads no files."

	self
		assertCollection: (CELTypeSignatureCase all select: [ :each | each isAboutYAML ] thenCollect: [ :each | each path ])
		hasSameElements: #( 'type_signatures/errors/duplicate_type_key' )
]

{ #category : 'tests' }
CELTypeSignaturesTest >> testSignatures [

	| cases |
	cases := CELTypeSignatureCase all.
	self assert: cases size equals: 50.
	cases
		reject: [ :each | each isAboutYAML ]
		thenDo: [ :each | self assert: each path -> each problems asArray equals: each path -> #(  ) ]
]
