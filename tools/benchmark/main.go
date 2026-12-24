// Command benchmark evaluates the rules of docs/speed.md for 100,000 objects
// with cel-go, to compare it with this library.
//
//	cd tools && go run ./benchmark
package main

import (
	"fmt"
	"log"
	"reflect"
	"time"

	"cel.dev/cel-go/cel"
	"cel.dev/cel-go/ext"
)

type Person struct {
	Name     string   `cel:"name"`
	Nickname string   `cel:"nickname"`
	Age      int64    `cel:"age"`
	Roles    []string `cel:"roles"`
}

var rules = []string{
	`user.age >= 18`,
	`user.age >= 18 && user.roles.exists(r, r == "editor")`,
	`user.age * 2 + 1 > 30 || user.nickname.startsWith("x")`,
	`user.name.matches("^P[0-9]+ .*$")`,
	`user.age > 3 ? user.roles.map(r, r + "!").size() > 1 : false`,
}

func main() {
	people := make([]*Person, 100000)
	maps := make([]map[string]any, len(people))
	for i := range people {
		p := &Person{Name: fmt.Sprintf("P%d Example", i+1), Nickname: "nick", Age: int64((i + 1) % 80), Roles: []string{"reader"}}
		if (i+1)%3 == 0 {
			p.Roles = append(p.Roles, "editor")
		}
		people[i] = p
		maps[i] = map[string]any{"name": p.Name, "nickname": p.Nickname, "age": p.Age, "roles": p.Roles}
	}
	objects, err := cel.NewEnv(
		ext.NativeTypes(reflect.TypeOf(&Person{}), ext.ParseStructTags(true)),
		cel.Variable("user", cel.ObjectType("main.Person")))
	check(err)
	dynamic, err := cel.NewEnv(cel.Variable("user", cel.MapType(cel.StringType, cel.DynType)))
	check(err)
	for _, rule := range rules {
		fmt.Printf("%-62s objects %4d ms, with cost %4d ms, maps %4d ms\n", rule,
			best(objects, rule, people),
			best(objects, rule, people, cel.CostLimit(1000000)),
			best(dynamic, rule, maps))
	}
}

// best answers the milliseconds of the fastest of five runs over all objects.
func best[T any](env *cel.Env, rule string, users []T, options ...cel.ProgramOption) int64 {
	ast, issues := env.Compile(rule)
	check(issues.Err())
	options = append(options, cel.EvalOptions(cel.OptOptimize))
	program, err := env.Program(ast, options...)
	check(err)
	fastest := time.Hour
	for run := 0; run < 5; run++ {
		start := time.Now()
		for _, user := range users {
			_, _, err := program.Eval(map[string]any{"user": user})
			check(err)
		}
		fastest = min(fastest, time.Since(start))
	}
	return fastest.Milliseconds()
}

func check(err error) {
	if err != nil {
		log.Fatal(err)
	}
}
