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
CELTypeSignaturesTest >> testSignatures [

	| cases |
	cases := CELTypeSignatureCase all reject: [ :each | each needsMessages or: [ each isAboutYAML ] ].
	self denyEmpty: cases.
	cases do: [ :each | self assert: each path -> each problems asArray equals: each path -> #(  ) ]
]

{ #category : 'tests' }
CELTypeSignaturesTest >> testWhatIsLeftOut [
	"Those that need the messages of the suite, and one that is about reading YAML: the library reads no files."

	self
		assertCollection: (CELTypeSignatureCase all
				 select: [ :each | each needsMessages or: [ each isAboutYAML ] ]
				 thenCollect: [ :each | each path copyAfterLast: $/ ])
		hasSameElements: #( 'message' 'message_in_collections' 'message_with_container' 'unqualified_message_type_with_container'
			   'type_message' 'duplicate_type_key' )
]
