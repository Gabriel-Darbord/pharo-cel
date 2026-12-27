"
I give functions for IP addresses and for their ranges in the notation of CIDR: `ip`, `isIP`, `ip.isCanonical`, `cidr`, `isCIDR`, and the functions of their values such as `isLoopback`, `family`, `containsIP` and `prefixLength`. They are those of Kubernetes too.

```smalltalk
CEL evaluate: ' cidr(""10.0.0.0/8"").containsIP(""10.1.2.3"") '. ""true""
```

My values are a CELIPAddress and a CELIPNetwork.
"
Class {
	#name : 'CELNetworkLibrary',
	#superclass : 'CELLibrary',
	#classInstVars : [
		'addressType',
		'networkType'
	],
	#category : 'CEL-Library',
	#package : 'CEL',
	#tag : 'Library'
}

{ #category : 'accessing' }
CELNetworkLibrary class >> addressType [

	^ addressType ifNil: [ addressType := CELType named: 'net.IP' ]
]

{ #category : 'class initialization' }
CELNetworkLibrary class >> forgetDefault [

	super forgetDefault.
	addressType := nil.
	networkType := nil
]

{ #category : 'testing' }
CELNetworkLibrary class >> isExtra [

	^ true
]

{ #category : 'accessing' }
CELNetworkLibrary class >> networkType [

	^ networkType ifNil: [ networkType := CELType named: 'net.CIDR' ]
]

{ #category : 'functions' }
CELNetworkLibrary >> address: aString [

	<cel: 'ip(string) -> net.IP' cost: #conversionCost:>
	^ (CELIPAddress fromString: aString) ifNil: [ self invalid: 'The text is no IP address' ]
]

{ #category : 'functions' }
CELNetworkLibrary >> addressOf: aNetwork [

	<cel: 'net.CIDR.ip() -> net.IP'>
	^ aNetwork address
]

{ #category : 'functions' }
CELNetworkLibrary >> familyOf: anAddress [

	<cel: 'net.IP.family() -> int'>
	^ anAddress version
]

{ #category : 'functions' }
CELNetworkLibrary >> isAddress: aString [

	<cel: 'isIP(string) -> bool' cost: #conversionCost:>
	^ (CELIPAddress fromString: aString) isNotNil
]

{ #category : 'functions' }
CELNetworkLibrary >> isCanonical: aString [
	"Whether the address is written as RFC 5952 wants it."

	<cel: 'ip.isCanonical(string) -> bool' cost: #conversionCost:>
	| address |
	address := self address: aString.
	^ address isCELValue
		  ifTrue: [ address asString = aString ]
		  ifFalse: [ address ]
]

{ #category : 'functions' }
CELNetworkLibrary >> isGlobalUnicast: anAddress [

	<cel: 'net.IP.isGlobalUnicast() -> bool'>
	^ anAddress isGlobalUnicast
]

{ #category : 'functions' }
CELNetworkLibrary >> isLinkLocalMulticast: anAddress [

	<cel: 'net.IP.isLinkLocalMulticast() -> bool'>
	^ anAddress isLinkLocalMulticast
]

{ #category : 'functions' }
CELNetworkLibrary >> isLinkLocalUnicast: anAddress [

	<cel: 'net.IP.isLinkLocalUnicast() -> bool'>
	^ anAddress isLinkLocalUnicast
]

{ #category : 'functions' }
CELNetworkLibrary >> isLoopback: anAddress [

	<cel: 'net.IP.isLoopback() -> bool'>
	^ anAddress isLoopback
]

{ #category : 'functions' }
CELNetworkLibrary >> isMask: aNetwork [

	<cel: 'net.CIDR.isMask() -> bool'>
	^ aNetwork isMask
]

{ #category : 'functions' }
CELNetworkLibrary >> isNetwork: aString [

	<cel: 'isCIDR(string) -> bool' cost: #conversionCost:>
	^ (CELIPNetwork fromString: aString) isNotNil
]

{ #category : 'functions' }
CELNetworkLibrary >> isUnspecified: anAddress [

	<cel: 'net.IP.isUnspecified() -> bool'>
	^ anAddress isUnspecified
]

{ #category : 'functions' }
CELNetworkLibrary >> masked: aNetwork [

	<cel: 'net.CIDR.masked() -> net.CIDR'>
	^ aNetwork masked
]

{ #category : 'functions' }
CELNetworkLibrary >> network: aString [

	<cel: 'cidr(string) -> net.CIDR' cost: #conversionCost:>
	^ (CELIPNetwork fromString: aString) ifNil: [ self invalid: 'The text is no range of IP addresses' ]
]

{ #category : 'functions' }
CELNetworkLibrary >> network: aNetwork includesAddress: anAddress [

	<cel: 'net.CIDR.containsIP(net.IP) -> bool'>
	^ aNetwork includes: anAddress
]

{ #category : 'functions' }
CELNetworkLibrary >> network: aNetwork includesAddressText: aString [

	<cel: 'net.CIDR.containsIP(string) -> bool' cost: #secondTextCost:>
	| address |
	address := self address: aString.
	^ address isCELValue
		  ifTrue: [ aNetwork includes: address ]
		  ifFalse: [ address ]
]

{ #category : 'functions' }
CELNetworkLibrary >> network: aNetwork includesNetwork: anotherNetwork [

	<cel: 'net.CIDR.containsCIDR(net.CIDR) -> bool'>
	^ aNetwork includesNetwork: anotherNetwork
]

{ #category : 'functions' }
CELNetworkLibrary >> network: aNetwork includesNetworkText: aString [

	<cel: 'net.CIDR.containsCIDR(string) -> bool' cost: #secondTextCost:>
	| network |
	network := self network: aString.
	^ network isCELValue
		  ifTrue: [ aNetwork includesNetwork: network ]
		  ifFalse: [ network ]
]

{ #category : 'functions' }
CELNetworkLibrary >> prefixLengthOf: aNetwork [

	<cel: 'net.CIDR.prefixLength() -> int'>
	^ aNetwork prefixLength
]

{ #category : 'costs' }
CELNetworkLibrary >> secondTextCost: sizes [

	^ sizes second * 0.1 + 1
]

{ #category : 'functions' }
CELNetworkLibrary >> textOf: aValue [

	<cel: 'string(net.IP) -> string' cost: #conversionCost: size: #textSize:>
	<cel: 'string(net.CIDR) -> string' cost: #conversionCost: size: #textSize:>
	^ aValue asString
]

{ #category : 'size rules' }
CELNetworkLibrary >> textSize: shapes [

	^ CELRange from: 2 to: 49
]

{ #category : 'accessing' }
CELNetworkLibrary >> types [

	^ {
		  self class addressType.
		  self class networkType }
]
