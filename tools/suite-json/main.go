// Command suite-json turns the official CEL conformance suite, written in the
// text form of Protobuf, into JSON that Pharo reads without Protobuf.
//
//	go run ./suite-json <cel-conformance checkout> <cel-spec checkout> <output directory>
package main

import (
	"bytes"
	"context"
	"encoding/json"
	"log"
	"os"
	"path/filepath"
	"strings"

	"github.com/bufbuild/protocompile"
	"go.yaml.in/yaml/v3"
	"google.golang.org/protobuf/encoding/protojson"
	"google.golang.org/protobuf/encoding/prototext"
	"google.golang.org/protobuf/reflect/protoreflect"
)

const (
	simpleProto = "cel/expr/conformance/test/simple.proto"
	envProto    = "cel/expr/conformance/test/env/suite.proto"
	envSuite    = "cel.expr.conformance.test.env.TestSuite"
)

func main() {
	if len(os.Args) != 4 {
		log.Fatal("usage: suite-json <cel-conformance checkout> <cel-spec checkout> <output directory>")
	}
	suite, spec, output := os.Args[1], os.Args[2], os.Args[3]
	compiler := protocompile.Compiler{
		Resolver: protocompile.WithStandardImports(&protocompile.SourceResolver{
			ImportPaths: []string{filepath.Join(suite, "proto"), filepath.Join(spec, "proto")},
		}),
	}
	files, err := compiler.Compile(context.Background(), simpleProto, envProto,
		"cel/expr/conformance/proto2/test_all_types.proto",
		"cel/expr/conformance/proto2/test_all_types_extensions.proto",
		"cel/expr/conformance/proto3/test_all_types.proto",
		"google/protobuf/any.proto", "google/protobuf/duration.proto", "google/protobuf/struct.proto",
		"google/protobuf/timestamp.proto", "google/protobuf/wrappers.proto")
	if err != nil {
		log.Fatal(err)
	}
	types := files.AsResolver()
	convert := func(pattern string, name protoreflect.FullName) {
		paths, err := filepath.Glob(filepath.Join(suite, pattern))
		if err != nil || len(paths) == 0 {
			log.Fatalf("no file matches %s", pattern)
		}
		messageType, err := types.FindMessageByName(name)
		if err != nil {
			log.Fatal(err)
		}
		for _, path := range paths {
			text, err := os.ReadFile(path)
			if err != nil {
				log.Fatal(err)
			}
			message := messageType.New().Interface()
			if err := (prototext.UnmarshalOptions{Resolver: types}).Unmarshal(text, message); err != nil {
				log.Fatalf("%s: %v", path, err)
			}
			raw, err := (protojson.MarshalOptions{UseProtoNames: true, Resolver: types}).Marshal(message)
			if err != nil {
				log.Fatalf("%s: %v", path, err)
			}
			if name == envSuite {
				if raw, err = withReadEnvironments(raw); err != nil {
					log.Fatalf("%s: %v", path, err)
				}
			}
			// protojson varies its white space on purpose; this one does not.
			var indented bytes.Buffer
			if err := json.Indent(&indented, raw, "", " "); err != nil {
				log.Fatal(err)
			}
			indented.WriteByte('\n')
			target := strings.TrimSuffix(filepath.Base(path), ".textproto") + ".json"
			if err := os.WriteFile(filepath.Join(output, target), indented.Bytes(), 0o644); err != nil {
				log.Fatal(err)
			}
		}
	}
	convert("tests/simple/testdata/*.textproto", "cel.expr.conformance.test.SimpleTestFile")
	convert("tests/env/testdata/*.textproto", envSuite)
}

// withReadEnvironments adds what each environment written in YAML says, as
// JSON: "env" beside "env_yaml", and "exported_env" beside "exported_env_yaml".
// A text that is not correct YAML gets nothing.
func withReadEnvironments(raw []byte) ([]byte, error) {
	var suite any
	if err := json.Unmarshal(raw, &suite); err != nil {
		return nil, err
	}
	addEnvironments(suite)
	return json.Marshal(suite)
}

func addEnvironments(node any) {
	switch value := node.(type) {
	case []any:
		for _, element := range value {
			addEnvironments(element)
		}
	case map[string]any:
		for _, name := range []string{"env", "exported_env"} {
			text, found := value[name+"_yaml"].(string)
			var read any
			if found && yaml.Unmarshal([]byte(text), &read) == nil {
				value[name] = read
			}
		}
		for name, element := range value {
			if name != "env" && name != "exported_env" {
				addEnvironments(element)
			}
		}
	}
}
