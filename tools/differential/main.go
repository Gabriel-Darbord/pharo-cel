// Command differential writes random expressions with random values, right and
// wrong ones, and what cel-go says about each, to compare it with this library.
//
//	cd tools && go run ./differential -count 50000 -seed 1 > expected.jsonl
//
// With -messages the expressions are about messages of Protobuf: those of the
// official suite, in proto2 and proto3, and those of the directory shop.
//
// Each line is a JSON object: "expr", the values of its variables as literals
// ("values"), the names that have an unknown value ("unknown"), and either
// "refused" with a message, or the deduced "type" with one of "value", "text",
// "error" and "isUnknown". With -messages there are also the "container", the
// values that are "messages", the "overloads" that cel-go chose, and whether a
// value was in an "optional" one.
package main

import (
	"bufio"
	"encoding/json"
	"flag"
	"fmt"
	"log"
	"math/rand"
	"os"
	"regexp"
	"strings"

	"cel.dev/cel-go/cel"
	"cel.dev/cel-go/common/types"
	"cel.dev/cel-go/common/types/ref"
	"cel.dev/cel-go/common/types/traits"
	"cel.dev/cel-go/ext"
	"cel.dev/expr"
	"google.golang.org/protobuf/encoding/protojson"
	"google.golang.org/protobuf/proto"
	"google.golang.org/protobuf/types/known/anypb"
)

type result struct {
	Expr      string                     `json:"expr"`
	Values    map[string]string          `json:"values,omitempty"`
	Unknown   []string                   `json:"unknown,omitempty"`
	Container string                     `json:"container,omitempty"`
	Messages  map[string]json.RawMessage `json:"messages,omitempty"`
	Overloads []string                   `json:"overloads,omitempty"`
	Optional  bool                       `json:"optional,omitempty"`
	Refused   string                     `json:"refused,omitempty"`
	Type      json.RawMessage            `json:"type,omitempty"`
	Value     json.RawMessage            `json:"value,omitempty"`
	Text      string                     `json:"text,omitempty"`
	Error     string                     `json:"error,omitempty"`
	IsUnknown bool                       `json:"isUnknown,omitempty"`
}

var variables = map[string]string{
	"i": "int", "j": "int", "u": "uint", "d": "double", "e": "double", "s": "string", "t": "string", "b": "bytes",
	"p": "bool", "q": "bool", "at": "timestamp", "dur": "duration", "x": "dyn", "li": "list(int)", "ls": "list(string)",
	"ld": "list(dyn)", "m": "map(string,int)", "md": "map(string,dyn)", "mi": "map(int,string)", "o": "opt(int)",
}

var celTypes = map[string]*cel.Type{
	"int": cel.IntType, "uint": cel.UintType, "double": cel.DoubleType, "string": cel.StringType, "bytes": cel.BytesType,
	"bool": cel.BoolType, "timestamp": cel.TimestampType, "duration": cel.DurationType, "dyn": cel.DynType,
	"list(int)": cel.ListType(cel.IntType), "list(string)": cel.ListType(cel.StringType), "list(dyn)": cel.ListType(cel.DynType),
	"map(string,int)": cel.MapType(cel.StringType, cel.IntType), "map(string,dyn)": cel.MapType(cel.StringType, cel.DynType),
	"map(int,string)": cel.MapType(cel.IntType, cel.StringType), "opt(int)": cel.OptionalType(cel.IntType),
}

// languageOptions answers the language and the extensions that this library has.
func languageOptions() []cel.EnvOption {
	return []cel.EnvOption{
		cel.OptionalTypes(), cel.EnableErrorOnBadPresenceTest(true), cel.EnableIdentifierEscapeSyntax(),
		ext.Bindings(), ext.Encoders(ext.EncodersVersion(1)), ext.Lists(), ext.Math(), ext.Strings(ext.StringsValidateFormatCalls(false)), ext.Sets(), ext.Regex(),
		ext.Network(), ext.TwoVarComprehensions(),
	}
}

func main() {
	count := flag.Int("count", 1000, "how many expressions")
	seed := flag.Int64("seed", 1, "the seed of the random numbers")
	messages := flag.Bool("messages", false, "write expressions about messages")
	flag.Parse()
	out := bufio.NewWriter(os.Stdout)
	defer out.Flush()
	encoder := json.NewEncoder(out)
	encoder.SetEscapeHTML(false)
	random := rand.New(rand.NewSource(*seed))
	if *messages {
		environments := messageEnvironments()
		generator := newMessageGenerator(random)
		for range *count {
			index := generator.random.Intn(len(environments))
			check(encoder.Encode(run(environments[index], generator, containers[index])))
		}
		return
	}
	options := languageOptions()
	for name, kind := range variables {
		options = append(options, cel.Variable(name, celTypes[kind]))
	}
	env, err := cel.NewEnv(options...)
	if err != nil {
		log.Fatal(err)
	}
	generator := newGenerator(random)
	for range *count {
		check(encoder.Encode(run(env, generator, "")))
	}
}

// run answers one random expression with what cel-go says about it.
func run(env *cel.Env, g *generator, container string) (r result) {
	g.text = g.shortened(g.program(), container)
	r.Expr, r.Container = g.text, container
	defer func() {
		if failure := recover(); failure != nil {
			r.Error = fmt.Sprintf("panic: %v", failure)
		}
	}()
	ast, issues := env.Compile(r.Expr)
	if issues.Err() != nil {
		r.Refused = strings.SplitN(issues.Err().Error(), "\n", 2)[0]
		return r
	}
	deduced, err := cel.TypeToExprType(ast.OutputType())
	if err != nil {
		log.Fatal(err)
	}
	r.Type = asJSON(deduced)
	aboutMessages := g.byKind != nil
	if aboutMessages {
		r.Overloads = overloadsOf(env, ast)
		r.Messages = map[string]json.RawMessage{}
	}
	r.Values = map[string]string{}
	values := map[string]any{}
	var patterns []*cel.AttributePatternType
	for _, name := range g.used() {
		if g.chance(3) {
			r.Unknown = append(r.Unknown, name)
			patterns = append(patterns, cel.AttributePattern(name))
			continue
		}
		if g.chance(1) {
			continue
		}
		if messageVariables[name] != nil && aboutMessages {
			message := g.messageFor(name, word.FindAllString(g.text, -1), 3)
			r.Messages[name], values[name] = asJSON(message), message
			continue
		}
		text := g.valueFor(variables[name])
		value, err := evaluate(env, text)
		if err != nil {
			continue
		}
		r.Values[name] = text
		values[name] = value
	}
	program, err := env.Program(ast, cel.EvalOptions(cel.OptPartialEval))
	if err != nil {
		r.Error = err.Error()
		return r
	}
	activation, err := cel.PartialVars(values, patterns...)
	if err != nil {
		log.Fatal(err)
	}
	value, _, err := program.Eval(activation)
	if err != nil {
		r.Error = err.Error()
		return r
	}
	if types.IsUnknown(value) {
		r.IsUnknown = true
		return r
	}
	// cel-go writes an optional value as the value that it holds.
	optional, isOptional := value.(*types.Optional)
	if isOptional && aboutMessages && optional.HasValue() {
		value, isOptional, r.Optional = optional.GetValue(), false, true
	}
	asProto, err := asCanonicalProto(value)
	if err != nil || isOptional {
		r.Text = value.Type().TypeName()
		return r
	}
	if r.Value, err = marshal(asProto); err != nil {
		// JSON has no form for a google.protobuf.Value that is infinite or NaN,
		// or for a text that is not UTF-8.
		r.Value, r.Text = nil, value.Type().TypeName()
	}
	return r
}

// asCanonicalProto is cel.ValueAsProto, which has an error for a message
// without a required field. Here such a message is written as it is.
func asCanonicalProto(value ref.Val) (*expr.Value, error) {
	asProto, err := cel.ValueAsProto(value)
	if err == nil {
		return asProto, nil
	}
	switch value := value.(type) {
	case traits.Mapper:
		entries := &expr.MapValue{}
		for it := value.Iterator(); it.HasNext() == types.True; {
			key := it.Next()
			keyAsProto, err := asCanonicalProto(key)
			if err != nil {
				return nil, err
			}
			valueAsProto, err := asCanonicalProto(value.Get(key))
			if err != nil {
				return nil, err
			}
			entries.Entries = append(entries.Entries, &expr.MapValue_Entry{Key: keyAsProto, Value: valueAsProto})
		}
		return &expr.Value{Kind: &expr.Value_MapValue{MapValue: entries}}, nil
	case traits.Lister:
		elements := &expr.ListValue{}
		for it := value.Iterator(); it.HasNext() == types.True; {
			element, err := asCanonicalProto(it.Next())
			if err != nil {
				return nil, err
			}
			elements.Values = append(elements.Values, element)
		}
		return &expr.Value{Kind: &expr.Value_ListValue{ListValue: elements}}, nil
	}
	message, isMessage := value.Value().(proto.Message)
	if !isMessage {
		return nil, err
	}
	packed := &anypb.Any{}
	if err := anypb.MarshalFrom(packed, message, proto.MarshalOptions{AllowPartial: true}); err != nil {
		return nil, err
	}
	return &expr.Value{Kind: &expr.Value_ObjectValue{ObjectValue: packed}}, nil
}

func evaluate(env *cel.Env, text string) (any, error) {
	ast, issues := env.Compile(text)
	if issues.Err() != nil {
		return nil, issues.Err()
	}
	program, err := env.Program(ast)
	if err != nil {
		return nil, err
	}
	value, _, err := program.Eval(cel.NoVars())
	return value, err
}

// Not every reader of JSON takes -0 for a double.
var negativeZero = regexp.MustCompile(`([:,\[] ?-0)([,}\]])`)

func marshal(message proto.Message) (json.RawMessage, error) {
	raw, err := protojson.MarshalOptions{UseProtoNames: true, AllowPartial: true}.Marshal(message)
	return negativeZero.ReplaceAll(raw, []byte("${1}.0$2")), err
}

func asJSON(message proto.Message) json.RawMessage {
	raw, err := marshal(message)
	if err != nil {
		log.Fatal(err)
	}
	return raw
}

func check(err error) {
	if err != nil {
		log.Fatal(err)
	}
}
