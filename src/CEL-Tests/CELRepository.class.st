"
I find the files of the repository that are not code, such as the official suite.

```smalltalk
CELRepository directory / 'conformance'
```
"
Class {
	#name : 'CELRepository',
	#superclass : 'Object',
	#category : 'CEL-Tests-Conformance',
	#package : 'CEL-Tests',
	#tag : 'Conformance'
}

{ #category : 'accessing' }
CELRepository class >> directory [
	"Loading keeps only the packages, so I look for the directory they come from: the clone when Iceberg has one, else the directory that Metacello loaded."

	| registration description |
	(IceRepository registeredRepositoryIncludingPackage: self package) ifNotNil: [ :repository |
		repository location ifNotNil: [ :directory | ^ directory asFileReference ] ].
	registration := MetacelloProjectRegistration
		                registrationForClassNamed: 'BaselineOfCEL'
		                ifAbsent: [ ^ self error: 'CEL was not loaded with its baseline: where is its repository?' ].
	description := registration repositoryDescriptions first.
	(#( 'tonel' 'filetree' ) includes: (description copyUpTo: $:)) ifFalse: [ ^ self error: 'No directory in ' , description ].
	^ ((description copyAfter: $:) withoutPrefix: '//') asFileReference parent
]

{ #category : 'accessing' }
CELRepository class >> fileNamed: aPath [

	| file |
	file := self directory resolve: aPath.
	file exists ifFalse: [ ^ self error: 'There is no file ' , file fullName ].
	^ file
]
