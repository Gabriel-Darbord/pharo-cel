// Command differential writes random expressions with random values, right and
// wrong ones, and what cel-go says about each, to compare it with this library.
//
//	cd tools && go run ./differential -count 50000 -seed 1 > expected.jsonl
//
// Each line is a JSON object: "expr", the values of its variables as literals
// ("values"), the names that have an unknown value ("unknown"), and either
// "refused" with a message, or the deduced "type" with one of "value", "text",
// "error" and "isUnknown".
package main

import (
	"bufio"
	"encoding/json"
	"flag"
	"fmt"
	"log"
	"math/rand"
	"os"
	"strings"

	"cel.dev/cel-go/cel"
	"cel.dev/cel-go/common/types"
	"cel.dev/cel-go/ext"
	"google.golang.org/protobuf/encoding/protojson"
	"google.golang.org/protobuf/proto"
)

type result struct {
	Expr      string            `json:"expr"`
	Values    map[string]string `json:"values,omitempty"`
	Unknown   []string          `json:"unknown,omitempty"`
	Refused   string            `json:"refused,omitempty"`
	Type      json.RawMessage   `json:"type,omitempty"`
	Value     json.RawMessage   `json:"value,omitempty"`
	Text      string            `json:"text,omitempty"`
	Error     string            `json:"error,omitempty"`
	IsUnknown bool              `json:"isUnknown,omitempty"`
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

func main() {
	count := flag.Int("count", 1000, "how many expressions")
	seed := flag.Int64("seed", 1, "the seed of the random numbers")
	flag.Parse()
	options := []cel.EnvOption{
		cel.OptionalTypes(), cel.EnableErrorOnBadPresenceTest(true), cel.EnableIdentifierEscapeSyntax(),
		ext.Bindings(), ext.Encoders(ext.EncodersVersion(1)), ext.Lists(), ext.Math(), ext.Strings(ext.StringsValidateFormatCalls(false)), ext.Sets(), ext.Regex(),
		ext.Network(), ext.TwoVarComprehensions(),
	}
	for name, kind := range variables {
		options = append(options, cel.Variable(name, celTypes[kind]))
	}
	env, err := cel.NewEnv(options...)
	if err != nil {
		log.Fatal(err)
	}
	out := bufio.NewWriter(os.Stdout)
	defer out.Flush()
	encoder := json.NewEncoder(out)
	encoder.SetEscapeHTML(false)
	generator := newGenerator(rand.New(rand.NewSource(*seed)))
	for range *count {
		if err := encoder.Encode(run(env, generator)); err != nil {
			log.Fatal(err)
		}
	}
}

// run answers one random expression with what cel-go says about it.
func run(env *cel.Env, g *generator) (r result) {
	r.Expr = g.program()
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
	_, isOptional := value.(*types.Optional)
	asProto, err := cel.ValueAsAlphaProto(value)
	if err != nil || isOptional {
		r.Text = value.Type().TypeName()
		return r
	}
	r.Value = asJSON(asProto)
	return r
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

func asJSON(message proto.Message) json.RawMessage {
	raw, err := protojson.MarshalOptions{UseProtoNames: true}.Marshal(message)
	if err != nil {
		log.Fatal(err)
	}
	return raw
}
