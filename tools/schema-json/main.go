// Command schema-json writes the messages and enumerations of some .proto
// files as JSON that Pharo reads without Protobuf: only names, types, labels,
// presence and defaults.
//
//	go run ./schema-json [-packed <directory>] <import directory> <output.json> <file.proto>...
//
// With -packed it also reads the official tests in that directory, and writes
// what is in each google.protobuf.Any that a rule writes as bytes.
package main

import (
	"context"
	"encoding/base64"
	"encoding/json"
	"flag"
	"fmt"
	"log"
	"os"
	"path/filepath"
	"sort"

	"cel.dev/cel-go/cel"
	"cel.dev/cel-go/common/ast"
	"cel.dev/cel-go/common/types"
	"github.com/bufbuild/protocompile"
	"google.golang.org/protobuf/proto"
	"google.golang.org/protobuf/reflect/protoreflect"
	"google.golang.org/protobuf/reflect/protoregistry"
	"google.golang.org/protobuf/types/dynamicpb"
)

type enum struct {
	Name   string  `json:"name"`
	Values []value `json:"values"`
}

type value struct {
	Name   string `json:"name"`
	Number int32  `json:"number"`
}

type message struct {
	Name   string  `json:"name"`
	Fields []field `json:"fields"`
}

type field struct {
	Name     string `json:"name"`
	Type     string `json:"type"`
	Key      string `json:"key,omitempty"`
	Label    string `json:"label"`
	Presence string `json:"presence"`
	Oneof    string `json:"oneof,omitempty"`
	Default  any    `json:"default,omitempty"`
	Extends  string `json:"extends,omitempty"`
	JSONName string `json:"jsonName"`
}

type packed struct {
	TypeURL string         `json:"typeUrl"`
	Bytes   string         `json:"bytes"`
	Fields  map[string]any `json:"fields"`
	Unknown string         `json:"unknown,omitempty"`
}

type schema struct {
	Enums      []enum    `json:"enums"`
	Messages   []message `json:"messages"`
	Extensions []field   `json:"extensions"`
	Packed     []packed  `json:"packed,omitempty"`
}

func main() {
	tests := flag.String("packed", "", "the directory of the official tests as JSON")
	flag.Parse()
	if flag.NArg() < 3 {
		log.Fatal("usage: schema-json [-packed <directory>] <import directory> <output.json> <file.proto>...")
	}
	compiler := protocompile.Compiler{
		Resolver: protocompile.WithStandardImports(&protocompile.SourceResolver{ImportPaths: []string{flag.Arg(0)}}),
	}
	files, err := compiler.Compile(context.Background(), flag.Args()[2:]...)
	if err != nil {
		log.Fatal(err)
	}
	result := schema{Enums: []enum{}, Messages: []message{}, Extensions: []field{}}
	for _, file := range files {
		result.addAll(file)
	}
	if *tests != "" {
		if result.Packed, err = packedIn(*tests, files.AsResolver()); err != nil {
			log.Fatal(err)
		}
	}
	raw, err := json.MarshalIndent(result, "", " ")
	if err != nil {
		log.Fatal(err)
	}
	if err := os.WriteFile(flag.Arg(1), append(raw, '\n'), 0o644); err != nil {
		log.Fatal(err)
	}
}

// container is a file or a message: both can define all of these.
type container interface {
	Enums() protoreflect.EnumDescriptors
	Messages() protoreflect.MessageDescriptors
	Extensions() protoreflect.ExtensionDescriptors
}

func (s *schema) addAll(from container) {
	for i := range from.Enums().Len() {
		descriptor := from.Enums().Get(i)
		result := enum{Name: string(descriptor.FullName())}
		for j := range descriptor.Values().Len() {
			each := descriptor.Values().Get(j)
			result.Values = append(result.Values, value{string(each.Name()), int32(each.Number())})
		}
		s.Enums = append(s.Enums, result)
	}
	for i := range from.Extensions().Len() {
		descriptor := from.Extensions().Get(i)
		result := fieldFor(descriptor)
		result.Name = string(descriptor.FullName())
		result.Extends = string(descriptor.ContainingMessage().FullName())
		s.Extensions = append(s.Extensions, result)
	}
	for i := range from.Messages().Len() {
		descriptor := from.Messages().Get(i)
		if descriptor.IsMapEntry() {
			continue
		}
		result := message{Name: string(descriptor.FullName()), Fields: []field{}}
		for j := range descriptor.Fields().Len() {
			result.Fields = append(result.Fields, fieldFor(descriptor.Fields().Get(j)))
		}
		s.Messages = append(s.Messages, result)
		s.addAll(descriptor)
	}
}

func fieldFor(descriptor protoreflect.FieldDescriptor) field {
	result := field{
		Name:     string(descriptor.Name()),
		Type:     typeOf(descriptor),
		Label:    "singular",
		Presence: "implicit",
		JSONName: descriptor.JSONName(),
	}
	switch {
	case descriptor.IsMap():
		result.Label = "map"
		result.Key = typeOf(descriptor.MapKey())
		result.Type = typeOf(descriptor.MapValue())
	case descriptor.IsList():
		result.Label = "repeated"
	case descriptor.Cardinality() == protoreflect.Required:
		result.Presence = "required"
	case descriptor.HasPresence():
		result.Presence = "explicit"
	}
	if oneof := descriptor.ContainingOneof(); oneof != nil && !oneof.IsSynthetic() {
		result.Oneof = string(oneof.Name())
	}
	if descriptor.HasDefault() {
		switch descriptor.Kind() {
		case protoreflect.EnumKind:
			result.Default = descriptor.DefaultEnumValue().Number()
		case protoreflect.BytesKind:
			result.Default = base64.StdEncoding.EncodeToString(descriptor.Default().Bytes())
		default:
			result.Default = descriptor.Default().Interface()
		}
	}
	return result
}

func typeOf(descriptor protoreflect.FieldDescriptor) string {
	switch {
	case descriptor.Message() != nil:
		return string(descriptor.Message().FullName())
	case descriptor.Enum() != nil:
		return string(descriptor.Enum().FullName())
	}
	return descriptor.Kind().String()
}

// packedIn reads the bytes of every google.protobuf.Any that an expression of
// the tests writes with constants.
func packedIn(directory string, resolver interface {
	protoregistry.ExtensionTypeResolver
	protoregistry.MessageTypeResolver
}) ([]packed, error) {
	paths, err := filepath.Glob(filepath.Join(directory, "*.json"))
	if err != nil {
		return nil, err
	}
	env, err := cel.NewEnv(cel.OptionalTypes(), cel.EnableIdentifierEscapeSyntax())
	if err != nil {
		return nil, err
	}
	found := map[string]packed{}
	for _, path := range paths {
		raw, err := os.ReadFile(path)
		if err != nil {
			return nil, err
		}
		var file struct {
			Section []struct {
				Test []struct{ Expr string }
			}
		}
		if err := json.Unmarshal(raw, &file); err != nil {
			continue // another kind of test
		}
		for _, section := range file.Section {
			for _, test := range section.Test {
				parsed, issues := env.Parse(test.Expr)
				if issues.Err() != nil {
					continue // some tests want an error here
				}
				ast.PreOrderVisit(parsed.NativeRep().Expr(), ast.NewExprVisitor(func(expr ast.Expr) {
					if expr.Kind() != ast.StructKind || expr.AsStruct().TypeName() != "google.protobuf.Any" {
						return
					}
					var typeURL string
					var bytes []byte
					for _, entry := range expr.AsStruct().Fields() {
						switch constant := entry.AsStructField().Value().AsLiteral().(type) {
						case types.String:
							typeURL = string(constant)
						case types.Bytes:
							bytes = constant
						}
					}
					if typeURL == "" || len(bytes) == 0 {
						return
					}
					each, err := unpacked(typeURL, bytes, resolver)
					if err != nil {
						log.Fatalf("%s: %v", test.Expr, err)
					}
					found[each.TypeURL+" "+each.Bytes] = each
				}))
			}
		}
	}
	result := make([]packed, 0, len(found))
	for _, each := range found {
		result = append(result, each)
	}
	sort.Slice(result, func(i, j int) bool { return result[i].Bytes < result[j].Bytes })
	return result, nil
}

func unpacked(typeURL string, bytes []byte, resolver interface {
	protoregistry.ExtensionTypeResolver
	protoregistry.MessageTypeResolver
}) (packed, error) {
	messageType, err := resolver.FindMessageByURL(typeURL)
	if err != nil {
		return packed{}, err
	}
	content := dynamicpb.NewMessage(messageType.Descriptor())
	if err := (proto.UnmarshalOptions{Resolver: resolver}).Unmarshal(bytes, content); err != nil {
		return packed{}, err
	}
	fields, err := plain(content)
	return packed{
		TypeURL: typeURL,
		Bytes:   base64.StdEncoding.EncodeToString(bytes),
		Fields:  fields,
		Unknown: base64.StdEncoding.EncodeToString(content.GetUnknown()),
	}, err
}

// plain answers the fields that are set. The JSON of Protobuf has no form for a
// google.protobuf.Any without a type, and the tests have one: here its two
// fields are written as they are.
func plain(content protoreflect.Message) (map[string]any, error) {
	result := map[string]any{}
	var err error
	content.Range(func(descriptor protoreflect.FieldDescriptor, value protoreflect.Value) bool {
		switch {
		case descriptor.IsMap() || descriptor.IsList():
			err = fmt.Errorf("the field %s has several values", descriptor.FullName())
		case descriptor.Message() != nil:
			result[string(descriptor.Name())], err = plain(value.Message())
		case descriptor.Kind() == protoreflect.BytesKind:
			result[string(descriptor.Name())] = base64.StdEncoding.EncodeToString(value.Bytes())
		default:
			result[string(descriptor.Name())] = value.Interface()
		}
		return err == nil
	})
	return result, err
}
