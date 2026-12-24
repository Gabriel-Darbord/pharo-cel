// Command case-folding writes the table of CELRegexCaseFolding: which
// characters differ only by their case, as the package regexp of Go sees it.
//
//	go run ./case-folding
//
// Each line is a run of characters: the first one, the last one, the step from
// one to the next, and what to add to get the smallest character of the group.
// A character that is the smallest of its group is in no run.
package main

import (
	"fmt"
	"unicode"
)

type run struct{ first, last, step, offset rune }

func main() {
	var runs []run
	for char := rune(0); char <= unicode.MaxRune; char++ {
		offset := smallest(char) - char
		if offset == 0 {
			continue
		}
		if len(runs) > 0 && runs[len(runs)-1].extend(char, offset) {
			continue
		}
		runs = append(runs, run{char, char, 1, offset})
	}
	fmt.Printf("Unicode %s\n", unicode.Version)
	for _, each := range runs {
		fmt.Printf("(%d %d %d %d)\n", each.first, each.last, each.step, each.offset)
	}
}

// smallest answers the smallest character of the group.
func smallest(char rune) rune {
	result := char
	for other := unicode.SimpleFold(char); other != char; other = unicode.SimpleFold(other) {
		result = min(result, other)
	}
	return result
}

// extend adds the character to the run if it goes on with it. The second
// character of a run decides the step, which is 1 or 2.
func (r *run) extend(char, offset rune) bool {
	step := char - r.last
	if offset != r.offset || step > 2 || (r.first != r.last && step != r.step) {
		return false
	}
	r.last, r.step = char, step
	return true
}
