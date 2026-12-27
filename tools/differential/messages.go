package main

import (
	"log"
	"math"
	"math/rand"
	"regexp"
	"slices"
	"sort"
	"strings"
	"time"

	"cel.dev/cel-go/cel"
	"cel.dev/cel-go/common/types"
	"cel.dev/cel-go/ext"
	"cel.dev/expr/conformance/proto2"
	"cel.dev/expr/conformance/proto3"
	"github.com/Gabriel-Darbord/pharo-cel/tools/shop"
	"github.com/Gabriel-Darbord/pharo-cel/tools/shop/legacy"
	"google.golang.org/protobuf/proto"
	"google.golang.org/protobuf/reflect/protoreflect"
	"google.golang.org/protobuf/types/known/anypb"
	"google.golang.org/protobuf/types/known/durationpb"
	"google.golang.org/protobuf/types/known/emptypb"
	"google.golang.org/protobuf/types/known/fieldmaskpb"
	"google.golang.org/protobuf/types/known/structpb"
	"google.golang.org/protobuf/types/known/timestamppb"
	"google.golang.org/protobuf/types/known/wrapperspb"
)

// The variables that hold a message, with an instance of its generated type.
var messageVariables = map[string]proto.Message{
	"two": &proto2.TestAllTypes{}, "nest": &proto2.NestedTestAllTypes{}, "strict": &proto2.TestRequired{},
	"three": &proto3.TestAllTypes{}, "tree": &proto3.NestedTestAllTypes{},
	"order": &shop.Order{}, "line": &shop.Order_Line{}, "place": &legacy.Address{},
}

var containers = []string{"", "shop", "shop.legacy", "cel.expr.conformance.proto2", "cel.expr.conformance.proto3"}

var extensions = []protoreflect.ExtensionType{
	proto2.E_Int32Ext, proto2.E_NestedExt, proto2.E_NestedEnumExt, proto2.E_RepeatedTestAllTypes,
	proto2.E_Proto2ExtensionScopedMessage_Int64Ext,
	legacy.E_DoorCode, legacy.E_Bells, legacy.E_Second, legacy.E_Rank,
}

// messageProductions has, for each type, the ways to make it with a message.
var messageProductions = map[string][]string{}

// The names of the messages that a rule can write, and of the constants of enumerations.
var messageNames, constants []string

var messageDescriptors = map[string]protoreflect.MessageDescriptor{}

// Most maps of the suite differ only in the types of their keys.
var skipped = regexp.MustCompile(`^map_(int64|uint32|bool)_|_(piece|cord|lazy_message)$`)

func messageEnvironments() []*cel.Env {
	options := append(languageOptions(), ext.Protos(), cel.EnableMacroCallTracking(),
		cel.TypeDescs(proto2.File_cel_expr_conformance_proto2_test_all_types_extensions_proto))
	names := make([]string, 0, len(messageVariables))
	for name := range messageVariables {
		names = append(names, name)
	}
	sort.Strings(names)
	for _, name := range names {
		message := messageVariables[name]
		descriptor := message.ProtoReflect().Descriptor()
		variables[name] = string(descriptor.FullName())
		options = append(options, cel.Types(message), cel.Variable(name, cel.ObjectType(string(descriptor.FullName()))))
		describe(descriptor)
		describeEnums(descriptor.ParentFile().Enums())
	}
	for _, name := range []string{"i", "u", "d", "s", "x", "p"} {
		options = append(options, cel.Variable(name, celTypes[variables[name]]))
	}
	for name := range variables {
		if messageVariables[name] == nil && !slices.Contains([]string{"i", "u", "d", "s", "x", "p"}, name) {
			delete(variables, name)
		}
	}
	for _, extension := range extensions {
		field := extension.TypeDescriptor()
		owner, kind, name := string(field.ContainingMessage().FullName()), kindOf(field), string(field.FullName())
		add(kind, "proto.getExt({"+owner+"}, "+name+")")
		add("bool", "proto.hasExt({"+owner+"}, "+name+")")
		add(kind, "{"+owner+"}.`"+name+"`")
		add(owner, owner+"{`"+name+"`: "+written(field, kind)+"}")
	}
	var environments []*cel.Env
	for _, container := range containers {
		env, err := cel.NewEnv(append(slices.Clone(options), cel.Container(container))...)
		if err != nil {
			log.Fatal(err)
		}
		environments = append(environments, env)
	}
	return environments
}

func add(kind, text string) { messageProductions[kind] = append(messageProductions[kind], text) }

func describeEnums(enums protoreflect.EnumDescriptors) {
	for i := range enums.Len() {
		enum := enums.Get(i)
		for j := range enum.Values().Len() {
			name := string(enum.FullName()) + "." + string(enum.Values().Get(j).Name())
			if !slices.Contains(constants, name) {
				constants = append(constants, name)
			}
		}
	}
}

// describe adds what a rule can do with a message, and with the messages in it.
func describe(message protoreflect.MessageDescriptor) {
	owner := string(message.FullName())
	if messageDescriptors[owner] != nil {
		return
	}
	messageDescriptors[owner] = message
	messageNames = append(messageNames, owner)
	describeEnums(message.Enums())
	add(owner, owner+"{}")
	add("bool", "{"+owner+"} == {"+owner+"}")
	add("bool", "{"+owner+"} != {"+owner+"}")
	add("bool", "{"+owner+"} in {list("+owner+")}")
	add("dyn", "dyn({"+owner+"})")
	fields := fieldsOf(message)
	for i, field := range fields {
		name, kind := string(field.Name()), kindOf(field)
		if name == "in" {
			name = "`in`"
		}
		add(kind, "{"+owner+"}."+name)
		add("bool", "has({"+owner+"}."+name+")")
		add("opt("+kind+")", "{"+owner+"}.?"+name)
		value := written(field, kind)
		add(owner, owner+"{"+name+": "+value+"}")
		add(owner, owner+"{?"+name+": {opt("+kind+")}}")
		other := fields[(i*7+3)%len(fields)] // now and then the same one
		if other.Name() != "in" && (other != field || i%5 == 1) {
			add(owner, owner+"{"+name+": "+value+", "+string(other.Name())+": "+written(other, kindOf(other))+"}")
			add(owner, owner+"{"+name+": "+value+", ?"+string(other.Name())+": {opt("+kindOf(other)+")}}")
		}
		if oneof := field.ContainingOneof(); oneof != nil && oneof.Fields().Len() > 1 {
			other := oneof.Fields().Get((field.Index() + 1) % oneof.Fields().Len())
			add(owner, owner+"{"+name+": "+value+", "+string(other.Name())+": "+written(other, kindOf(other))+"}")
		}
		if !field.IsMap() && field.Message() != nil && !strings.HasPrefix(string(field.Message().FullName()), "google.") {
			describe(field.Message())
		}
	}
}

func fieldsOf(message protoreflect.MessageDescriptor) []protoreflect.FieldDescriptor {
	var fields []protoreflect.FieldDescriptor
	for i := range message.Fields().Len() {
		// These have the names of keywords, and the suite has a test for each.
		if field := message.Fields().Get(i); !skipped.MatchString(string(field.Name())) && (field.Number() < 400 || field.Number() > 516) {
			fields = append(fields, field)
		}
	}
	return fields
}

// written answers what a rule writes into the field: mostly of the right type,
// and with the right size.
func written(field protoreflect.FieldDescriptor, kind string) string {
	if field.IsMap() || field.IsList() {
		return "{" + kind + "}"
	}
	switch field.Kind() {
	case protoreflect.EnumKind:
		return "{enum}"
	case protoreflect.Int32Kind, protoreflect.Sint32Kind, protoreflect.Sfixed32Kind:
		return "{small}"
	}
	return "{" + kind + "}"
}

func kindOf(field protoreflect.FieldDescriptor) string {
	if field.IsMap() {
		return "map(" + kindOfOne(field.MapKey()) + "," + kindOfOne(field.MapValue()) + ")"
	}
	if field.IsList() {
		return "list(" + kindOfOne(field) + ")"
	}
	return kindOfOne(field)
}

var wellKnown = map[protoreflect.FullName]string{
	"google.protobuf.Any": "dyn", "google.protobuf.Value": "dyn", "google.protobuf.Struct": "map(string,dyn)",
	"google.protobuf.ListValue": "list(dyn)", "google.protobuf.Timestamp": "timestamp", "google.protobuf.Duration": "duration",
	"google.protobuf.Int64Value": "wrapper(int)", "google.protobuf.Int32Value": "wrapper(int)",
	"google.protobuf.UInt64Value": "wrapper(uint)", "google.protobuf.UInt32Value": "wrapper(uint)",
	"google.protobuf.DoubleValue": "wrapper(double)", "google.protobuf.FloatValue": "wrapper(double)",
	"google.protobuf.StringValue": "wrapper(string)", "google.protobuf.BytesValue": "wrapper(bytes)",
	"google.protobuf.BoolValue": "wrapper(bool)",
}

func kindOfOne(field protoreflect.FieldDescriptor) string {
	switch field.Kind() {
	case protoreflect.MessageKind, protoreflect.GroupKind:
		if kind, found := wellKnown[field.Message().FullName()]; found {
			return kind
		}
		return string(field.Message().FullName())
	case protoreflect.EnumKind:
		if field.Enum().FullName() == "google.protobuf.NullValue" {
			return "null"
		}
		return "int"
	case protoreflect.BoolKind:
		return "bool"
	case protoreflect.StringKind:
		return "string"
	case protoreflect.BytesKind:
		return "bytes"
	case protoreflect.FloatKind, protoreflect.DoubleKind:
		return "double"
	case protoreflect.Uint32Kind, protoreflect.Uint64Kind, protoreflect.Fixed32Kind, protoreflect.Fixed64Kind:
		return "uint"
	}
	return "int"
}

// newMessageGenerator writes expressions about messages, and half of the time
// something that has no message in it.
func newMessageGenerator(random *rand.Rand) *generator {
	g := newGenerator(random)
	literals["enum"] = append(slices.Clone(constants), "0", "1", "2", "7", "-1")
	literals["int"] = append(literals["int"], constants...)
	g.roots = append([]string{"bool", "bool", "bool", "dyn", "int", "string", "double"}, messageNames...)
	g.byKind = messageProductions
	return g
}

// used names of fields, so that a message has some of what the rule asks for.
var word = regexp.MustCompile(`[a-z][a-z0-9_]*`)

// fillMessage sets some fields of a message, and rather those that the rule names.
func (g *generator) fillMessage(message protoreflect.Message, names []string, depth int) {
	fields := fieldsOf(message.Descriptor())
	for _, extension := range extensions {
		if extension.TypeDescriptor().ContainingMessage().FullName() == message.Descriptor().FullName() {
			fields = append(fields, extension.TypeDescriptor())
		}
	}
	for _, field := range fields {
		percent := 100 / len(fields)
		if slices.Contains(names, string(field.Name())) {
			percent = 60
		}
		if field.Cardinality() == protoreflect.Required {
			percent = 90
		}
		if !g.chance(percent) || depth <= 0 && field.Message() != nil && !field.IsMap() && kindOfOne(field) == string(field.Message().FullName()) {
			continue
		}
		switch {
		case field.IsMap():
			for range g.random.Intn(3) {
				value := message.NewField(field).Map().NewValue()
				if value = g.valueOf(field.MapValue(), value, names, depth-1); value.IsValid() {
					message.Mutable(field).Map().Set(g.valueOf(field.MapKey(), protoreflect.Value{}, names, 0).MapKey(), value)
				}
			}
		case field.IsList():
			for range g.random.Intn(3) {
				if value := g.valueOf(field, message.NewField(field).List().NewElement(), names, depth-1); value.IsValid() {
					message.Mutable(field).List().Append(value)
				}
			}
		default:
			if value := g.valueOf(field, message.NewField(field), names, depth-1); value.IsValid() {
				message.Set(field, value)
			}
		}
	}
}

// valueOf answers a random value for one place. The one that is given holds an
// empty message if the place is for a message.
func (g *generator) valueOf(field protoreflect.FieldDescriptor, empty protoreflect.Value, names []string, depth int) protoreflect.Value {
	switch field.Kind() {
	case protoreflect.BoolKind:
		return protoreflect.ValueOfBool(g.chance(50))
	case protoreflect.StringKind:
		return protoreflect.ValueOfString(one(g, []string{"", "a", "abc", "é😀", "Hello World"}))
	case protoreflect.BytesKind:
		return protoreflect.ValueOfBytes(one(g, [][]byte{{}, []byte("a"), {0xff, 0}, []byte("abc")}))
	case protoreflect.EnumKind:
		if field.Enum().FullName() == "google.protobuf.NullValue" {
			return protoreflect.ValueOfEnum(0)
		}
		return protoreflect.ValueOfEnum(one(g, []protoreflect.EnumNumber{0, 1, 2, 7, -1, 33, 34}))
	case protoreflect.Int32Kind, protoreflect.Sint32Kind, protoreflect.Sfixed32Kind:
		return protoreflect.ValueOfInt32(one(g, []int32{0, 1, 2, -1, 42, math.MaxInt32, math.MinInt32}))
	case protoreflect.Int64Kind, protoreflect.Sint64Kind, protoreflect.Sfixed64Kind:
		return protoreflect.ValueOfInt64(one(g, []int64{0, 1, 2, -1, 42, math.MaxInt64, math.MinInt64}))
	case protoreflect.Uint32Kind, protoreflect.Fixed32Kind:
		return protoreflect.ValueOfUint32(one(g, []uint32{0, 1, 2, 42, math.MaxUint32}))
	case protoreflect.Uint64Kind, protoreflect.Fixed64Kind:
		return protoreflect.ValueOfUint64(one(g, []uint64{0, 1, 2, 42, math.MaxUint64}))
	case protoreflect.FloatKind:
		return protoreflect.ValueOfFloat32(one(g, []float32{0, float32(math.Copysign(0, -1)), 1, 0.1, 1.5, -2.5, float32(math.NaN()), math.MaxFloat32}))
	case protoreflect.DoubleKind:
		return protoreflect.ValueOfFloat64(one(g, []float64{0, math.Copysign(0, -1), 1, 0.1, 1.5, 1e300, math.NaN(), math.Inf(1)}))
	}
	if well := g.wellKnownValue(field.Message().FullName(), names, depth); well != nil {
		return protoreflect.ValueOfMessage(well.ProtoReflect())
	}
	if depth < 0 {
		return protoreflect.Value{}
	}
	g.fillMessage(empty.Message(), names, depth)
	return empty
}

// wellKnownValue answers nil for a message that some schema of ours defines.
func (g *generator) wellKnownValue(name protoreflect.FullName, names []string, depth int) proto.Message {
	switch name {
	case "google.protobuf.Any":
		return g.packed(names, depth)
	case "google.protobuf.Value":
		return one(g, []*structpb.Value{structpb.NewNullValue(), structpb.NewBoolValue(true), structpb.NewNumberValue(1.5),
			structpb.NewStringValue("a"), structpb.NewListValue(g.list()), structpb.NewStructValue(g.object())})
	case "google.protobuf.Struct":
		return g.object()
	case "google.protobuf.ListValue":
		return g.list()
	case "google.protobuf.Timestamp":
		return &timestamppb.Timestamp{Seconds: one(g, []int64{0, 1, 1700000000, -5}), Nanos: one(g, []int32{0, 500000000, 1})}
	case "google.protobuf.Duration":
		return durationpb.New(one(g, []time.Duration{0, 1, 3600000000000, -1500000000}))
	case "google.protobuf.Empty":
		return &emptypb.Empty{}
	case "google.protobuf.FieldMask":
		return &fieldmaskpb.FieldMask{Paths: one(g, [][]string{nil, {"a"}, {"limit", "first_name"}})}
	case "google.protobuf.BoolValue":
		return wrapperspb.Bool(g.chance(50))
	case "google.protobuf.StringValue":
		return wrapperspb.String(one(g, []string{"", "a", "é"}))
	case "google.protobuf.BytesValue":
		return wrapperspb.Bytes(one(g, [][]byte{{}, []byte("a")}))
	case "google.protobuf.Int32Value":
		return wrapperspb.Int32(one(g, []int32{0, 1, -1}))
	case "google.protobuf.Int64Value":
		return wrapperspb.Int64(one(g, []int64{0, 1, math.MaxInt64}))
	case "google.protobuf.UInt32Value":
		return wrapperspb.UInt32(one(g, []uint32{0, 1, 7}))
	case "google.protobuf.UInt64Value":
		return wrapperspb.UInt64(one(g, []uint64{0, 1, math.MaxUint64}))
	case "google.protobuf.FloatValue":
		return wrapperspb.Float(one(g, []float32{0, 0.1, 1.5}))
	case "google.protobuf.DoubleValue":
		return wrapperspb.Double(one(g, []float64{0, 0.1, 1.5}))
	}
	return nil
}

func (g *generator) object() *structpb.Struct {
	result, err := structpb.NewStruct(one(g, []map[string]any{{}, {"a": 1.0}, {"a": "b", "c": []any{nil, true}}, {"a": map[string]any{"a": 2.0}}}))
	if err != nil {
		log.Fatal(err)
	}
	return result
}

func (g *generator) list() *structpb.ListValue {
	result, err := structpb.NewList(one(g, [][]any{{}, {1.0}, {"a", nil}, {map[string]any{"a": 1.0}}}))
	if err != nil {
		log.Fatal(err)
	}
	return result
}

// packed answers a google.protobuf.Any with a message, a value or nothing in it.
func (g *generator) packed(names []string, depth int) proto.Message {
	content := g.wellKnownValue(one(g, []protoreflect.FullName{"google.protobuf.Int64Value", "google.protobuf.StringValue",
		"google.protobuf.Struct", "google.protobuf.Duration", "google.protobuf.Value", "google.protobuf.DoubleValue"}), names, depth)
	switch {
	case g.chance(10):
		return &anypb.Any{}
	case depth >= 0 && g.chance(60):
		content = g.messageFor(one(g, []string{"line", "place", "order", "two", "three", "strict"}), names, depth-1)
	}
	result, err := anypb.New(content)
	if err != nil {
		return &anypb.Any{} // a required field is missing
	}
	return result
}

func (g *generator) messageFor(variable string, names []string, depth int) proto.Message {
	message := messageVariables[variable].ProtoReflect().New()
	g.fillMessage(message, names, depth)
	return message.Interface()
}

// shortened leaves the name of the container out in half of the expressions.
func (g *generator) shortened(text, container string) string {
	if container == "" || g.chance(50) {
		return text
	}
	return strings.ReplaceAll(text, container+".", "")
}

// Operators that the tree of this library does not write as calls.
var noCalls = []string{"_&&_", "_||_", "_?_:_", "_[_]", "_[?_]", "_?._"}

// overloadsOf answers what cel-go chose for each call that the text writes, or
// nil if a macro wrote some of them.
func overloadsOf(env *cel.Env, checked *cel.Ast) []string {
	native := checked.NativeRep()
	if len(native.SourceInfo().MacroCalls()) > 0 {
		return nil
	}
	signatures := map[string]string{}
	for _, function := range env.Functions() {
		name := function.Name()
		if name == "in" || name == "_in_" {
			name = "@in" // older names of the operator
		}
		for _, overload := range function.OverloadDecls() {
			signatures[overload.ID()] = name + "(" + typesText(overload.ArgTypes()) + ")"
			if slices.Contains(noCalls, name) {
				signatures[overload.ID()] = ""
			}
		}
	}
	result := []string{}
	for _, reference := range native.ReferenceMap() {
		var chosen []string
		for _, id := range reference.OverloadIDs {
			if signatures[id] != "" {
				chosen = append(chosen, signatures[id])
			}
		}
		if len(chosen) > 0 {
			sort.Strings(chosen)
			result = append(result, strings.Join(chosen, " | "))
		}
	}
	sort.Strings(result)
	return result
}

// typesText writes types as this library does, and a type parameter as ~.
func typesText(kinds []*cel.Type) string {
	texts := make([]string, len(kinds))
	for i, each := range kinds {
		switch {
		case each.Kind() == types.TypeParamKind:
			texts[i] = "~"
		case len(each.Parameters()) > 0:
			texts[i] = each.TypeName() + "<" + typesText(each.Parameters()) + ">"
		default:
			texts[i] = strings.TrimPrefix(strings.TrimPrefix(each.TypeName(), "google.protobuf."), "net.")
		}
	}
	return strings.ToLower(strings.Join(texts, ","))
}
