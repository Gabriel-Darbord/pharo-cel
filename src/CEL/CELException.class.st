"
I am the superclass of all that this library signals. Handle me to handle a rule that cannot be read, that has a wrong type, that gave an error, or that reached its limit.

```smalltalk
[ CEL evaluate: '1 +' ]
	on: CELException
	do: [ :exception | exception messageText ].
```
"
Class {
	#name : 'CELException',
	#superclass : 'Error',
	#category : 'CEL-Errors',
	#package : 'CEL',
	#tag : 'Errors'
}
