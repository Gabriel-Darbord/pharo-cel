package main

import (
	"math/rand"
	"regexp"
	"slices"
	"sort"
	"strconv"
	"strings"
)

// A generator writes random expressions. Most have correct types.
type generator struct {
	random *rand.Rand
	names  []string            // the variables, always in the same order
	scope  map[string]string   // the names an expression can use, with their types
	count  int                 // of the names made so far
	text   string              // the last program
	roots  []string            // more types that a program can have
	byKind map[string][]string // more productions, by the type of the result
}

var scalars = []string{"int", "uint", "double", "string", "bytes", "bool", "timestamp", "duration", "dyn", "null", "type"}
var keys = []string{"int", "uint", "string", "bool"}
var identifier = regexp.MustCompile(`[a-z]+`)

func newGenerator(random *rand.Rand) *generator {
	g := &generator{random: random, scope: map[string]string{}}
	for name, kind := range variables {
		g.names = append(g.names, name)
		g.scope[name] = kind
	}
	sort.Strings(g.names)
	return g
}

func (g *generator) chance(percent int) bool { return g.random.Intn(100) < percent }

func one[T any](g *generator, from []T) T { return from[g.random.Intn(len(from))] }

// program answers a whole expression. A few get a mistake in their text.
func (g *generator) program() string {
	g.count = 0
	kind := one(g, scalars)
	if g.chance(30) {
		kind = one(g, []string{"list(" + kind + ")", "map(string," + kind + ")", "map(int," + kind + ")"})
	} else if g.chance(40) {
		kind = "bool"
	}
	if len(g.roots) > 0 {
		kind = one(g, g.roots)
	}
	g.text = g.expression(kind, 1+g.random.Intn(4))
	if g.chance(3) {
		g.text = g.damaged(g.text)
	}
	return g.text
}

func (g *generator) damaged(text string) string {
	letters := []rune(text)
	at := g.random.Intn(len(letters))
	switch g.random.Intn(3) {
	case 0:
		return string(letters[:at]) + string(letters[at+1:])
	case 1:
		return string(letters[:at]) + one(g, strings.Split(`( ) [ ] { } . , ? : ! - + " ' \ & | 0 a = < $ @ #`, " ")) + string(letters[at:])
	}
	return string(letters[:at])
}

// used answers the variables that the last program names.
func (g *generator) used() []string {
	var used []string
	words := identifier.FindAllString(g.text, -1)
	for _, name := range g.names {
		if slices.Contains(words, name) {
			used = append(used, name)
		}
	}
	return used
}

// expression answers one of the type, or of another type now and then.
func (g *generator) expression(kind string, depth int) string {
	if g.chance(2) {
		return g.expression(one(g, scalars), depth)
	}
	if g.chance(2) {
		return "dyn(" + g.expression(one(g, scalars), depth) + ")"
	}
	if depth <= 0 || strings.HasPrefix(kind, "~") || kind == "small" || kind == "enum" || g.chance(10) {
		return g.leaf(kind)
	}
	if more := g.byKind[kind]; len(more) > 0 && g.chance(75) {
		return g.fill(one(g, more), map[string]string{}, depth-1)
	}
	for {
		candidate := one(g, productions)
		// Those that fit any type would else be nearly all of them.
		if len(candidate.result) == 1 && g.chance(70) {
			continue
		}
		if bound, fits := match(candidate.result, kind); fits {
			return g.fill(candidate.text, bound, depth-1)
		}
	}
}

// match answers what the letters of the pattern stand for.
func match(pattern, kind string) (map[string]string, bool) {
	if pattern == "T" {
		return map[string]string{"T": kind}, true
	}
	if pattern == kind {
		return map[string]string{}, true
	}
	name, arguments, generic := parts(pattern)
	kindName, kindArguments, _ := parts(kind)
	if !generic || name != kindName {
		return nil, false
	}
	bound := map[string]string{}
	for i, argument := range arguments {
		if len(argument) != 1 && argument != kindArguments[i] {
			return nil, false
		}
		bound[argument] = kindArguments[i]
	}
	return bound, true
}

// parts splits a type such as map(string,list(int)).
func parts(kind string) (name string, arguments []string, generic bool) {
	name, rest, generic := strings.Cut(kind, "(")
	if !generic {
		return name, nil, false
	}
	depth, start := 0, 0
	rest = rest[:len(rest)-1]
	for i, letter := range rest {
		switch {
		case letter == '(':
			depth++
		case letter == ')':
			depth--
		case letter == ',' && depth == 0:
			arguments = append(arguments, rest[start:i])
			start = i + 1
		}
	}
	return name, append(arguments, rest[start:]), true
}

var hole = regexp.MustCompile(`\{[~a-zA-Z][a-z0-9A-Z(),._]*\}|<[a-z]+(=[A-Z])?>`)

// fill replaces the holes of a production from left to right.
func (g *generator) fill(text string, bound map[string]string, depth int) string {
	for _, letter := range []string{"T", "U"} {
		if bound[letter] == "" {
			bound[letter] = one(g, scalars)
		}
	}
	if bound["K"] == "" {
		bound["K"] = one(g, keys)
	}
	var made []string
	first, waiting := "", ""
	filled := hole.ReplaceAllStringFunc(text, func(found string) string {
		inside := found[1 : len(found)-1]
		if found[0] == '<' {
			g.count++
			name := inside[:1] + strconv.Itoa(g.count)
			made = append(made, name)
			if _, letter, found := strings.Cut(inside, "="); found {
				waiting = bound[letter]
			} else {
				g.scope[name] = elementType(inside, first)
			}
			return name
		}
		kind := substitute(inside, bound)
		if first == "" {
			first = kind
		}
		written := g.expression(kind, depth)
		if waiting != "" {
			// The value of cel.bind does not see its own name.
			g.scope[made[0]], waiting = waiting, ""
		}
		if needsParentheses(text, written) {
			return "(" + written + ")"
		}
		return written
	})
	for _, name := range made {
		delete(g.scope, name)
	}
	return filled
}

func substitute(kind string, bound map[string]string) string {
	var out strings.Builder
	for i, letter := range kind {
		alone := (i == 0 || strings.ContainsRune("(,", rune(kind[i-1]))) && (i == len(kind)-1 || strings.ContainsRune("),", rune(kind[i+1])))
		if value, found := bound[string(letter)]; found && alone {
			out.WriteString(value)
		} else {
			out.WriteRune(letter)
		}
	}
	return out.String()
}

// elementType answers the type of a variable that a macro makes: i is a
// position, x an element, k a key, v a value and o what an optional value has.
func elementType(name, collection string) string {
	_, arguments, _ := parts(collection)
	switch {
	case name == "i":
		return "int"
	case name == "v" && len(arguments) == 2:
		return arguments[1]
	case len(arguments) > 0:
		return arguments[0]
	}
	return "dyn"
}

// needsParentheses says whether the text of an argument could be read in
// another way at its place. Now and then nothing is added, on purpose.
func needsParentheses(text, written string) bool {
	return !strings.HasPrefix(text, "[") && strings.ContainsAny(written, " -!?") && !strings.HasSuffix(text, ")") ||
		strings.HasPrefix(text, "{") && strings.ContainsAny(written, " -!?")
}

func (g *generator) leaf(kind string) string {
	if kind == "small" || kind == "enum" {
		return one(g, literals[kind])
	}
	if strings.HasPrefix(kind, "~") {
		text := one(g, literals[kind])
		if g.chance(8) {
			text = g.leaf("string")
		}
		// cel-go refuses some wrong constants before it runs. This is none.
		return "(" + text + ` + "")`
	}
	var names []string
	for name, scoped := range g.scope {
		if scoped == kind {
			names = append(names, name)
		}
	}
	if len(names) > 0 && g.chance(60) {
		sort.Strings(names)
		return one(g, names)
	}
	return g.valueFor(kind)
}

// valueFor answers an expression without variables.
func (g *generator) valueFor(kind string) string {
	name, arguments, _ := parts(kind)
	switch name {
	case "dyn":
		return "dyn(" + g.valueFor(one(g, []string{"int", "uint", "double", "string", "bytes", "bool", "null", "timestamp", "duration",
			"list(int)", "list(dyn)", "map(string,int)", "map(string,dyn)", "map(int,string)"})) + ")"
	case "list":
		return "[" + strings.Join(g.values(arguments[0]), ", ") + "]"
	case "map":
		var entries []string
		for i, value := range g.values(arguments[1]) {
			// Names and small numbers, so that a rule finds them sometimes.
			key := g.valueFor(arguments[0])
			if arguments[0] == "string" {
				key = strconv.Quote(string(rune('a' + i)))
			} else if arguments[0] == "int" {
				key = strconv.Itoa(i)
			}
			entries = append(entries, key+": "+value)
		}
		return "{" + strings.Join(entries, ", ") + "}"
	case "opt":
		if g.chance(30) {
			return "optional.none()"
		}
		return "optional.of(" + g.valueFor(arguments[0]) + ")"
	case "wrapper":
		if g.chance(30) {
			return "null"
		}
		return g.valueFor(arguments[0])
	case "int":
		if g.chance(30) {
			return strconv.FormatInt(int64(g.random.Uint64())>>g.random.Intn(64), 10)
		}
	case "double":
		if g.chance(30) {
			return strconv.FormatFloat(g.random.NormFloat64()*1000, 'e', -1, 64)
		}
	}
	if len(literals[name]) == 0 {
		return kind + "{}" // a message
	}
	return one(g, literals[name])
}

func (g *generator) values(kind string) []string {
	var values []string
	for range g.random.Intn(4) {
		values = append(values, g.valueFor(kind))
	}
	return values
}
