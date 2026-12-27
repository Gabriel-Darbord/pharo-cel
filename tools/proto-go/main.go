// Command proto-go writes the Go code for .proto files, without protoc.
//
//	go run ./proto-go . shop/legacy/legacy.proto shop/shop.proto
package main

import (
	"bytes"
	"context"
	"log"
	"os"
	"os/exec"
	"path/filepath"

	"github.com/bufbuild/protocompile"
	"github.com/bufbuild/protocompile/protoutil"
	"google.golang.org/protobuf/proto"
	"google.golang.org/protobuf/reflect/protoreflect"
	"google.golang.org/protobuf/types/pluginpb"
)

func main() {
	if len(os.Args) < 3 {
		log.Fatal("usage: proto-go <directory> <file.proto>...")
	}
	directory, names := os.Args[1], os.Args[2:]
	compiler := protocompile.Compiler{
		SourceInfoMode: protocompile.SourceInfoStandard,
		Resolver:       protocompile.WithStandardImports(&protocompile.SourceResolver{ImportPaths: []string{directory}}),
	}
	files, err := compiler.Compile(context.Background(), names...)
	check(err)
	request := &pluginpb.CodeGeneratorRequest{FileToGenerate: names, Parameter: proto.String("paths=source_relative")}
	seen := map[string]bool{}
	for _, file := range files {
		addTo(request, file, seen)
	}
	input, err := proto.Marshal(request)
	check(err)
	command := exec.Command("go", "run", "google.golang.org/protobuf/cmd/protoc-gen-go")
	command.Stdin, command.Stderr = bytes.NewReader(input), os.Stderr
	output, err := command.Output()
	check(err)
	response := &pluginpb.CodeGeneratorResponse{}
	check(proto.Unmarshal(output, response))
	if response.Error != nil {
		log.Fatal(*response.Error)
	}
	for _, file := range response.File {
		check(os.WriteFile(filepath.Join(directory, file.GetName()), []byte(file.GetContent()), 0o644))
	}
}

// addTo adds a file after the files that it imports.
func addTo(request *pluginpb.CodeGeneratorRequest, file protoreflect.FileDescriptor, seen map[string]bool) {
	if seen[file.Path()] {
		return
	}
	seen[file.Path()] = true
	for i := range file.Imports().Len() {
		addTo(request, file.Imports().Get(i).FileDescriptor, seen)
	}
	request.ProtoFile = append(request.ProtoFile, protoutil.ProtoFromFileDescriptor(file))
}

func check(err error) {
	if err != nil {
		log.Fatal(err)
	}
}
