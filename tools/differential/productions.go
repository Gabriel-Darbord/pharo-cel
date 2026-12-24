package main

// What an expression can be made of. The left side is the type of the
// result, and {t} in the text stands for an expression of the type t. T, U and
// K are any type: K one that can be the key of a map. <x> makes a new variable
// that the rest of the text may use. ~t is a text that often is a correct one
// for its place, such as a pattern for ~regex.
var productions = []struct{ result, text string }{
	// Operators.
	{"int", "{int} + {int}"}, {"int", "{int} - {int}"}, {"int", "{int} * {int}"},
	{"int", "{int} / {int}"}, {"int", "{int} % {int}"}, {"int", "-{int}"},
	{"uint", "{uint} + {uint}"}, {"uint", "{uint} - {uint}"}, {"uint", "{uint} * {uint}"},
	{"uint", "{uint} / {uint}"}, {"uint", "{uint} % {uint}"},
	{"double", "{double} + {double}"}, {"double", "{double} - {double}"},
	{"double", "{double} * {double}"}, {"double", "{double} / {double}"}, {"double", "-{double}"},
	{"string", "{string} + {string}"}, {"bytes", "{bytes} + {bytes}"},
	{"list(T)", "{list(T)} + {list(T)}"},
	{"duration", "{duration} + {duration}"}, {"duration", "{duration} - {duration}"},
	{"duration", "{timestamp} - {timestamp}"},
	{"timestamp", "{timestamp} + {duration}"}, {"timestamp", "{duration} + {timestamp}"},
	{"timestamp", "{timestamp} - {duration}"},
	{"bool", "{T} == {T}"}, {"bool", "{T} != {T}"}, {"bool", "{list(T)} == {list(T)}"},
	{"bool", "{map(K,T)} == {map(K,T)}"}, {"bool", "{dyn} == {dyn}"}, {"bool", "{dyn} != {dyn}"},
	{"bool", "{T} < {T}"}, {"bool", "{T} <= {T}"}, {"bool", "{T} > {T}"}, {"bool", "{T} >= {T}"},
	{"bool", "{int} < {uint}"}, {"bool", "{uint} >= {int}"}, {"bool", "{int} > {double}"},
	{"bool", "{double} <= {int}"}, {"bool", "{uint} < {double}"}, {"bool", "{double} >= {uint}"},
	{"bool", "dyn({int}) == {double}"}, {"bool", "dyn({uint}) == {int}"}, {"bool", "{dyn} < {dyn}"},
	{"bool", "{bool} && {bool}"}, {"bool", "{bool} || {bool}"}, {"bool", "!{bool}"},
	{"bool", "{bool} && {bool} && {bool}"}, {"bool", "{bool} || {bool} && {bool}"},
	{"bool", "{T} in {list(T)}"}, {"bool", "{K} in {map(K,T)}"}, {"bool", "{dyn} in {list(dyn)}"},
	{"T", "{bool} ? {T} : {T}"}, {"T", "({T})"},
	{"T", "{list(T)}[{small}]"}, {"T", "{map(K,T)}[{K}]"},
	{"T", "{map(string,T)}.a"}, {"bool", "has({map(string,T)}.a)"},
	{"dyn", "dyn({T})"}, {"dyn", "{dyn}.a"}, {"dyn", "{dyn}[{K}]"}, {"dyn", "{dyn} + {dyn}"},
	{"list(T)", "[{T}]"}, {"list(T)", "[{T}, {T}]"}, {"list(T)", "[{T}, {T}, {T}]"},
	{"list(T)", "[?{opt(T)}, {T}]"},
	{"map(K,T)", "{{K}: {T}}"}, {"map(K,T)", "{{K}: {T}, {K}: {T}}"}, {"map(K,T)", "{?{K}: {opt(T)}}"},

	// Macros.
	{"bool", "{list(T)}.all(<x>, {bool})"}, {"bool", "{list(T)}.exists(<x>, {bool})"},
	{"bool", "{list(T)}.exists_one(<x>, {bool})"}, {"bool", "{map(K,T)}.all(<k>, {bool})"},
	{"bool", "{map(K,T)}.exists(<k>, {bool})"},
	{"list(T)", "{list(T)}.filter(<x>, {bool})"}, {"list(T)", "{list(U)}.map(<x>, {T})"},
	{"list(T)", "{list(U)}.map(<x>, {bool}, {T})"}, {"int", "{map(K,T)}.map(<k>, {U}).size()"},
	{"bool", "{list(T)}.all(<i>, <x>, {bool})"}, {"bool", "{map(K,T)}.exists(<k>, <v>, {bool})"},
	{"bool", "{map(K,T)}.existsOne(<k>, <v>, {bool})"},
	{"list(T)", "{list(U)}.transformList(<i>, <x>, {T})"},
	{"map(K,T)", "{map(K,U)}.transformMap(<k>, <v>, {T})"},
	{"map(K,T)", "{map(K,U)}.transformMap(<k>, <v>, {bool}, {T})"},
	{"map(K,T)", "{list(U)}.transformMapEntry(<i>, <x>, {{K}: {T}})"},
	{"T", "cel.bind(<b=U>, {U}, {T})"},
	{"opt(T)", "{opt(U)}.optMap(<o>, {T})"}, {"opt(T)", "{opt(U)}.optFlatMap(<o>, {opt(T)})"},
	{"list(T)", "{list(T)}.sortBy(<x>, {int})"}, {"list(T)", "{list(T)}.sortBy(<x>, {string})"},

	// Conversions.
	{"int", "int({uint})"}, {"int", "int({double})"}, {"int", "int({~number})"}, {"int", "int({timestamp})"},
	{"uint", "uint({int})"}, {"uint", "uint({double})"}, {"uint", "uint({~number})"},
	{"double", "double({int})"}, {"double", "double({uint})"}, {"double", "double({~number})"},
	{"string", "string({int})"}, {"string", "string({uint})"}, {"string", "string({double})"},
	{"string", "string({bytes})"}, {"string", "string({timestamp})"}, {"string", "string({duration})"},
	{"string", "string({bool})"}, {"bytes", "bytes({string})"}, {"bool", "bool({~bool})"},
	{"timestamp", "timestamp({~timestamp})"}, {"timestamp", "timestamp({int})"},
	{"duration", "duration({~duration})"},
	{"type", "type({T})"}, {"bool", "type({dyn}) == {type}"},
	{"int", "size({string})"}, {"int", "{bytes}.size()"}, {"int", "{list(T)}.size()"}, {"int", "size({map(K,T)})"},

	// Texts.
	{"bool", "{string}.contains({string})"}, {"bool", "{string}.startsWith({string})"},
	{"bool", "{string}.endsWith({string})"}, {"bool", "{string}.matches({~regex})"},
	{"string", "{string}.charAt({small})"}, {"int", "{string}.indexOf({string})"},
	{"int", "{string}.indexOf({string}, {small})"}, {"int", "{string}.lastIndexOf({string})"},
	{"int", "{string}.lastIndexOf({string}, {small})"}, {"string", "{string}.lowerAscii()"},
	{"string", "{string}.upperAscii()"}, {"string", "{string}.trim()"}, {"string", "{string}.reverse()"},
	{"string", "{string}.replace({string}, {string})"}, {"string", "{string}.replace({string}, {string}, {small})"},
	{"list(string)", "{string}.split({string})"}, {"list(string)", "{string}.split({string}, {small})"},
	{"string", "{string}.substring({small})"}, {"string", "{string}.substring({small}, {small})"},
	{"string", "{list(string)}.join()"}, {"string", "{list(string)}.join({string})"},
	{"string", "strings.quote({string})"}, {"string", "{~format}.format([{int}])"},
	{"string", "{~format}.format([{double}])"}, {"string", "{~format}.format([{T}, {U}])"},
	{"string", "base64.encode({bytes})"}, {"bytes", "base64.decode({~base64})"},
	{"opt(string)", "regex.extract({string}, {~regex})"}, {"list(string)", "regex.extractAll({string}, {~regex})"},
	{"string", "regex.replace({string}, {~regex}, {~replacement})"},
	{"string", "regex.replace({string}, {~regex}, {~replacement}, {small})"},

	// Times.
	{"int", "{timestamp}.getFullYear()"}, {"int", "{timestamp}.getMonth()"}, {"int", "{timestamp}.getDate()"},
	{"int", "{timestamp}.getDayOfMonth()"}, {"int", "{timestamp}.getDayOfWeek()"}, {"int", "{timestamp}.getDayOfYear()"},
	{"int", "{timestamp}.getHours()"}, {"int", "{timestamp}.getMinutes()"}, {"int", "{timestamp}.getSeconds()"},
	{"int", "{timestamp}.getMilliseconds()"}, {"int", "{timestamp}.getHours({~zone})"},
	{"int", "{timestamp}.getDate({~zone})"}, {"int", "{timestamp}.getMinutes({~zone})"},
	{"int", "{timestamp}.getDayOfWeek({~zone})"}, {"int", "{timestamp}.getDayOfYear({~zone})"},
	{"int", "{duration}.getHours()"}, {"int", "{duration}.getMinutes()"}, {"int", "{duration}.getSeconds()"},

	// Numbers.
	{"int", "math.greatest({int}, {int})"}, {"int", "math.least({list(int)})"},
	{"double", "math.greatest({double}, {double}, {double})"}, {"double", "math.least({list(double)})"},
	{"dyn", "math.greatest({int}, {double})"}, {"dyn", "math.least({uint}, {int})"},
	{"int", "math.abs({int})"}, {"double", "math.abs({double})"}, {"int", "math.sign({int})"},
	{"double", "math.sign({double})"}, {"double", "math.ceil({double})"}, {"double", "math.floor({double})"},
	{"double", "math.round({double})"}, {"double", "math.trunc({double})"},
	{"bool", "math.isNaN({double})"}, {"bool", "math.isInf({double})"}, {"bool", "math.isFinite({double})"},
	{"int", "math.bitAnd({int}, {int})"}, {"int", "math.bitOr({int}, {int})"}, {"int", "math.bitXor({int}, {int})"},
	{"int", "math.bitNot({int})"}, {"int", "math.bitShiftLeft({int}, {small})"},
	{"int", "math.bitShiftRight({int}, {small})"}, {"uint", "math.bitShiftLeft({uint}, {small})"},
	{"uint", "math.bitShiftRight({uint}, {small})"}, {"uint", "math.bitNot({uint})"},
	{"double", "math.sqrt({double})"}, {"double", "math.sqrt({int})"},

	// Lists and sets.
	{"list(T)", "{list(T)}.distinct()"}, {"list(T)", "{list(T)}.reverse()"},
	{"list(T)", "{list(T)}.slice({small}, {small})"}, {"list(int)", "{list(int)}.sort()"},
	{"list(string)", "{list(string)}.sort()"}, {"list(double)", "{list(double)}.sort()"},
	{"list(T)", "{list(list(T))}.flatten()"}, {"list(dyn)", "{list(dyn)}.flatten({small})"},
	{"list(int)", "lists.range({small})"}, {"opt(T)", "{list(T)}.first()"}, {"opt(T)", "{list(T)}.last()"},
	{"bool", "sets.contains({list(T)}, {list(T)})"}, {"bool", "sets.equivalent({list(T)}, {list(T)})"},
	{"bool", "sets.intersects({list(T)}, {list(T)})"},

	// Optional values.
	{"opt(T)", "optional.of({T})"}, {"opt(T)", "optional.none()"}, {"opt(T)", "optional.ofNonZeroValue({T})"},
	{"T", "{opt(T)}.orValue({T})"}, {"T", "{opt(T)}.value()"}, {"bool", "{opt(T)}.hasValue()"},
	{"opt(T)", "{opt(T)}.or({opt(T)})"}, {"opt(T)", "{map(K,T)}[?{K}]"}, {"opt(T)", "{list(T)}[?{small}]"},
	{"opt(T)", "{map(string,T)}.?a"}, {"opt(dyn)", "{dyn}.?a"}, {"list(T)", "optional.unwrap([{opt(T)}, {opt(T)}])"},

	// Networks.
	{"bool", "isIP({~ip})"}, {"bool", "isCIDR({~cidr})"}, {"bool", "ip.isCanonical({~ip})"},
	{"bool", "ip({~ip}).isLoopback()"}, {"int", "ip({~ip}).family()"}, {"bool", "ip({~ip}).isGlobalUnicast()"},
	{"string", "string(ip({~ip}))"}, {"bool", "cidr({~cidr}).containsIP({~ip})"},
	{"bool", "cidr({~cidr}).containsCIDR({~cidr})"}, {"int", "cidr({~cidr}).prefixLength()"},
	{"string", "string(cidr({~cidr}).masked())"},
}

// The values stay away from the places where cel-go is known to differ, which
// docs/conformance.md lists: durations of more than 292 years, texts of times
// with an offset or a small "t", texts of numbers with "_".
var literals = map[string][]string{
	"int": {"0", "1", "2", "-1", "3", "7", "10", "42", "-5", "255", "0x1F", "1000000007", "4294967296",
		"9223372036854775807", "-9223372036854775808", "9007199254740993", "9223372036854775808"},
	"small": {"0", "0", "0", "1", "1", "1", "2", "2", "3", "5", "-1", "64"},
	"uint": {"0u", "1u", "2u", "3u", "7u", "42u", "0xFFu", "18446744073709551615u", "9223372036854775808u",
		"4294967295u", "18446744073709551616u"},
	"double": {"0.0", "1.0", "-1.0", "0.1", "0.5", "1.5", "2.5", "-2.5", "3.14159", "1e10", "1e300", "-1e300", "5e-324",
		"9007199254740993.0", "9223372036854775807.0", "18446744073709551616.0", "double('NaN')", "double('Infinity')", "-double('inf')", "1.7976931348623157e308", "-0.0"},
	"string": {`""`, `"a"`, `"b"`, `"abc"`, `"Hello World"`, `'it\'s'`, `"é"`, `"日本語"`, `"😀!"`, `"a,b,,c"`,
		`"  x\t"`, `"line\nnext"`, `r"\d"`, `"\u00e9\U0001F600\x41\101"`, `"true"`, `"aAbB"`, `"""q"q"""`, `"abcabcabc"`},
	"bytes": {`b""`, `b"a"`, `b"abc"`, `b"\xff\x00"`, `b"\303\251"`, `b'é'`, `bytes("😀")`, `b"\xc3\x28"`},
	"bool":  {"true", "false"},
	"null":  {"null"},
	"timestamp": {`timestamp("2026-12-24T10:11:12Z")`, `timestamp("1970-01-01T00:00:00Z")`, `timestamp("1969-12-31T23:59:59.999Z")`,
		`timestamp("2024-02-29T23:30:00.123456789Z")`, `timestamp("2080-12-31T23:59:59.999999999Z")`, `timestamp("1875-01-01T00:00:00Z")`, `timestamp("2025-03-30T01:30:00Z")`, "timestamp(1700000000)"},
	"duration": {`duration("1h")`, `duration("90m30.5s")`, `duration("-1.5s")`, `duration("0s")`, `duration("1ms")`, `duration("48h")`,
		`duration("3ns")`, `duration("-2h45m")`, `duration("87600h")`},
	"type":         {"int", "uint", "double", "string", "bytes", "bool", "list", "map", "null_type", "type", "google.protobuf.Duration", "google.protobuf.Timestamp"},
	"~number":      {`"0"`, `"42"`, `"-7"`, `"+3"`, `"9223372036854775807"`, `"9223372036854775808"`, `"1.5"`, `"1e3"`, `"NaN"`, `"-Infinity"`, `" 1"`, `"0x10"`, `"abc"`, `""`, `"18446744073709551615"`, `"1e400"`, `".5"`},
	"~bool":        {`"true"`, `"false"`, `"TRUE"`, `"t"`, `"0"`, `"1"`, `"yes"`, `"False"`, `"F"`, `"tRue"`},
	"~timestamp":   {`"2026-01-01T00:00:00Z"`, `"2026-01-01"`, `"2026-13-01T00:00:00Z"`, `"2025-02-29T00:00:00Z"`, `"2024-02-29T12:00:00.5Z"`, `"10000-01-01T00:00:00Z"`, `"2026-01-01T24:00:00Z"`, `"2026-01-01T00:00:60Z"`},
	"~duration":    {`"1h"`, `"1.5h"`, `"-3m"`, `"1h2m3s4ms5us6ns"`, `"1"`, `"0"`, `""`, `"1d"`, `"+5s"`, `".5s"`, `"1.s"`, `"1µs"`, `"1h 2m"`},
	"~regex":       {`"a"`, `"^a.*c$"`, `"[a-z]+"`, `"(a|b)+"`, `"\\d+"`, `"(b)(c)"`, `"(?i)HELLO"`, `"("`, `"a{2,3}"`, `"(?P<n>a)b"`, `"\\bw"`, `"[[:upper:]]"`, `"x*"`, `"\\pL"`, `"(?=a)"`, `"a(b)?"`, `""`, `"[^a]"`, `"(?m)^n"`, `"a**"`},
	"~replacement": {`"-"`, `"\\0"`, `"[\\1]"`, `"\\2"`, `"\\\\"`, `"\\x"`, `""`},
	"~format":      {`"%d"`, `"%s"`, `"%f"`, `"%.2f"`, `"%e"`, `"%.3e"`, `"%x"`, `"%X"`, `"%o"`, `"%b"`, `"%s and %s"`, `"%d%%"`, `"%s %d"`, `"%q"`, `"plain"`, `"%"`, `"%.1f %s"`},
	"~base64":      {`"YWJj"`, `"YQ=="`, `"YQ"`, `"/+8="`, `"?"`, `""`, `"YW Jj"`},
	"~zone":        {`"UTC"`, `"Europe/Paris"`, `"America/New_York"`, `"+05:30"`, `"-08:00"`, `"Asia/Kathmandu"`, `"02:00"`, `"Nowhere/Land"`, `""`, `"Australia/Sydney"`},
	"~ip":          {`"127.0.0.1"`, `"10.0.0.7"`, `"::1"`, `"2001:db8::ff"`, `"2001:DB8:0::1"`, `"256.1.1.1"`, `"1.2.3"`, `"::ffff:1.2.3.4"`, `"fe80::1%eth0"`, `"01.2.3.4"`, `""`},
	"~cidr":        {`"10.0.0.0/8"`, `"10.1.2.3/16"`, `"::/0"`, `"2001:db8::/32"`, `"10.0.0.0/33"`, `"10.0.0.0"`, `"127.0.0.0/8"`, `"10.0.0.0/08"`},
}
