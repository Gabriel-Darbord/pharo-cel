// Command kubernetes collects validation rules from the documentation of
// Kubernetes, the objects of its examples, and what cel-go answers for them.
//
//	cd tools && go run ./kubernetes <website> ../conformance/kubernetes
//
// <website> is a clone of github.com/kubernetes/website. The command writes
// objects.json, with the examples as JSON, and rules.json. When the
// documentation says what a rule answers, cel-go must answer the same.
package main

import (
	"bytes"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"io/fs"
	"log"
	"os"
	"path/filepath"
	"reflect"
	"slices"
	"strings"

	"cel.dev/cel-go/cel"
	"cel.dev/cel-go/common/types/ref"
	"cel.dev/cel-go/ext"
	"go.yaml.in/yaml/v3"
	"google.golang.org/protobuf/encoding/protojson"
)

type object = map[string]any

type rule struct {
	Source     string     `json:"source"`
	Expression string     `json:"expression"`
	Variables  []variable `json:"variables,omitempty"`
	Cases      []answer   `json:"cases"`
}

type variable struct {
	Name       string `json:"name"`
	Expression string `json:"expression"`
}

// answer has the names of the objects that a rule gets, by variable, and what
// cel-go says.
type answer struct {
	Objects    map[string]string `json:"objects"`
	Documented bool              `json:"documented,omitempty"`
	Value      json.RawMessage   `json:"value,omitempty"`
	Error      string            `json:"error,omitempty"`
}

type collector struct {
	objects map[string]any
	used    map[string]any
	env     *cel.Env
	rules   []rule
}

func main() {
	if len(os.Args) != 3 {
		log.Fatal("usage: kubernetes <website> <output directory>")
	}
	env, err := cel.NewEnv(
		cel.OptionalTypes(), cel.CrossTypeNumericComparisons(true), ext.Strings(ext.StringsVersion(2)), ext.Network(),
		cel.Variable("object", cel.DynType), cel.Variable("oldObject", cel.DynType), cel.Variable("params", cel.DynType),
		cel.Variable("namespaceObject", cel.DynType), cel.Variable("request", cel.DynType), cel.Variable("variables", cel.DynType),
		cel.Variable("self", cel.DynType), cel.Variable("oldSelf", cel.DynType), cel.Variable("claims", cel.DynType),
		cel.Variable("user", cel.DynType))
	check(err)
	c := &collector{objects: map[string]any{}, used: map[string]any{}, env: env}
	examples := filepath.Join(os.Args[1], "content", "en", "examples")
	c.readExamples(examples)
	for name, text := range written {
		var value any
		check(yaml.Unmarshal([]byte(text), &value))
		c.objects[name] = value
	}
	for _, p := range policies {
		c.collectPolicy(examples, p)
	}
	for _, d := range documented {
		c.collectDocumented(d)
	}
	write(filepath.Join(os.Args[2], "objects.json"), c.used)
	write(filepath.Join(os.Args[2], "rules.json"), c.rules)
	count := 0
	for _, r := range c.rules {
		count += len(r.Cases)
	}
	fmt.Printf("%d rules, %d objects, %d answers\n", len(c.rules), len(c.used), count)
}

// readExamples names each object by its file and its place in the file. The
// pod that a Deployment or a DaemonSet makes is an object too.
func (c *collector) readExamples(directory string) {
	check(filepath.WalkDir(directory, func(path string, entry fs.DirEntry, err error) error {
		if err != nil || entry.IsDir() || filepath.Ext(path) != ".yaml" {
			return err
		}
		name, err := filepath.Rel(directory, path)
		check(err)
		for index, each := range readObjects(path) {
			key := name
			if index > 0 {
				key = fmt.Sprintf("%s#%d", name, index+1)
			}
			c.objects[key] = each
			if spec, found := each["spec"].(object); found {
				if template, found := spec["template"].(object); found {
					c.objects[key+" pod"] = template
				}
			}
		}
		return nil
	}))
}

// readObjects skips what is no YAML: some examples are only parts of a file.
func readObjects(path string) (found []object) {
	content, err := os.ReadFile(path)
	check(err)
	decoder := yaml.NewDecoder(bytes.NewReader(content))
	for {
		var value any
		err := decoder.Decode(&value)
		if errors.Is(err, io.EOF) || err != nil {
			return found
		}
		if each, isObject := value.(object); isObject {
			found = append(found, each)
		}
	}
}

// ofKind answers the names of the examples of a kind, in order.
func (c *collector) ofKind(kind string) (names []string) {
	for name, value := range c.objects {
		each, isObject := value.(object)
		if isObject && (each["kind"] == kind || kind == "Pod" && strings.HasSuffix(name, " pod")) {
			names = append(names, name)
		}
	}
	slices.Sort(names)
	return names
}

func (c *collector) collectPolicy(directory string, p policy) {
	for _, each := range readObjects(filepath.Join(directory, p.file)) {
		if each["kind"] == "List" {
			each = each["items"].([]any)[0].(object)
		}
		spec, found := each["spec"].(object)
		if !found || each["kind"] == "ValidatingAdmissionPolicyBinding" {
			continue
		}
		var variables []variable
		for _, v := range list(spec["variables"]) {
			variables = append(variables, variable{v["name"].(string), v["expression"].(string)})
		}
		bindings := c.bindingsFor(p)
		for _, field := range []string{"matchConditions", "validations", "auditAnnotations"} {
			for _, part := range list(spec[field]) {
				for _, name := range []string{"expression", "messageExpression", "valueExpression"} {
					if text, found := part[name].(string); found {
						r := rule{Source: p.file, Expression: text}
						if strings.Contains(text, "variables.") {
							r.Variables = variables
						}
						for _, names := range bindings {
							r.Cases = append(r.Cases, c.answer(r, names))
						}
						c.add(r)
					}
				}
			}
		}
	}
}

// bindingsFor gives each object together with each of the others that a
// policy uses.
func (c *collector) bindingsFor(p policy) []map[string]string {
	found := []map[string]string{{}}
	for _, name := range sortedKeys(p.objects) {
		var next []map[string]string
		for _, value := range c.namesFor(p.objects[name]) {
			for _, before := range found {
				binding := map[string]string{name: value}
				for k, v := range before {
					binding[k] = v
				}
				next = append(next, binding)
			}
		}
		found = next
	}
	return found
}

func (c *collector) namesFor(texts []string) (names []string) {
	for _, each := range texts {
		if kind, isKind := strings.CutPrefix(each, "kind "); isKind {
			names = append(names, c.ofKind(kind)...)
		} else {
			names = append(names, each)
		}
	}
	return names
}

func (c *collector) collectDocumented(d example) {
	r := rule{Source: d.source, Expression: d.rule}
	for _, each := range d.cases {
		found := c.answer(r, each.objects)
		if each.says != "" {
			found.Documented = true
			if got := string(found.Value) + found.Error; !strings.Contains(got, each.says) {
				log.Fatalf("%s: the documentation says %s, cel-go %s", d.rule, each.says, got)
			}
		}
		r.Cases = append(r.Cases, found)
	}
	c.add(r)
}

// add leaves out a rule that is there already: some examples repeat others.
func (c *collector) add(r rule) {
	for i, each := range c.rules {
		if each.Expression == r.Expression && reflect.DeepEqual(each.Variables, r.Variables) {
			for _, one := range r.Cases {
				if !slices.ContainsFunc(each.Cases, func(a answer) bool { return reflect.DeepEqual(a.Objects, one.Objects) }) {
					c.rules[i].Cases = append(c.rules[i].Cases, one)
				}
			}
			return
		}
	}
	c.rules = append(c.rules, r)
}

func (c *collector) answer(r rule, names map[string]string) answer {
	bindings := map[string]any{}
	for name, key := range names {
		value, found := c.objects[key]
		if !found {
			log.Fatalf("no object %s", key)
		}
		c.used[key] = value
		bindings[name] = value
	}
	variables := map[string]any{}
	bindings["variables"] = variables
	for _, each := range r.Variables {
		if value, err := c.evaluate(each.Expression, bindings); err == nil {
			variables[each.Name] = value
		}
	}
	value, err := c.evaluate(r.Expression, bindings)
	if err != nil {
		return answer{Objects: names, Error: err.Error()}
	}
	asProto, err := cel.ValueAsAlphaProto(value)
	check(err)
	raw, err := protojson.MarshalOptions{UseProtoNames: true}.Marshal(asProto)
	check(err)
	return answer{Objects: names, Value: raw}
}

func (c *collector) evaluate(text string, bindings map[string]any) (value ref.Val, err error) {
	ast, issues := c.env.Compile(text)
	check(issues.Err())
	program, err := c.env.Program(ast)
	check(err)
	value, _, err = program.Eval(bindings)
	return value, err
}

func list(value any) (found []object) {
	if all, isList := value.([]any); isList {
		for _, each := range all {
			found = append(found, each.(object))
		}
	}
	return found
}

func sortedKeys[V any](m map[string]V) (keys []string) {
	for key := range m {
		keys = append(keys, key)
	}
	slices.Sort(keys)
	return keys
}

func write(path string, value any) {
	var buffer bytes.Buffer
	encoder := json.NewEncoder(&buffer)
	encoder.SetEscapeHTML(false)
	encoder.SetIndent("", " ")
	check(encoder.Encode(value))
	check(os.WriteFile(path, buffer.Bytes(), 0o644))
}

func check(err error) {
	if err != nil {
		log.Fatal(err)
	}
}
