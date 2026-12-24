"
I am signalled for a signature that cannot be read, such as `list<>`, or that names an unknown type. It is a mistake of the program that declares a variable or a function, not of a rule.

```smalltalk
CELSignatureReader readType: 'list<' ""CELSignatureError: Invalid type signature, in """"list<""""""
```
"
Class {
	#name : 'CELSignatureError',
	#superclass : 'CELException',
	#category : 'CEL-Errors',
	#package : 'CEL',
	#tag : 'Errors'
}
