"
I say what is wrong with the text of a regular expression.

```smalltalk
[ CELRegex on: 'a(b' ] on: CELRegexError do: [ :error | error messageText ] ""'A """"("""" is not closed'""
```
"
Class {
	#name : 'CELRegexError',
	#superclass : 'Error',
	#category : 'CEL-Regex',
	#package : 'CEL',
	#tag : 'Regex'
}
