"
I load CEL, which depends on no other project:

- `Core`: the library.
- `Inspector`: the library, and the panes that show a rule in an inspector.
- `default`: the same as `Inspector`.
- `Tests`: all of this, and the tests.

The tests read files of the repository. The other groups need the packages only.
"
Class {
	#name : 'BaselineOfCEL',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfCEL',
	#package : 'BaselineOfCEL'
}

{ #category : 'baselines' }
BaselineOfCEL >> baseline: spec [

	<baseline>
	spec for: #common do: [
			spec package: 'CEL'.
			spec package: 'CEL-Tests' with: [ spec requires: #( 'CEL' ) ].
			spec group: 'Core' with: #( 'CEL' ).
			spec group: 'default' with: #( 'Core' ).
			spec group: 'Tests' with: #( 'default' 'CEL-Tests' ) ]
]
