package main

import (
	"fmt"
	"io"
	"os"
	"regexp"
	"strconv"
	"strings"
)

type OpType int
const (
	OpAppend OpType = iota
	OpMul
	OpDiv
	OpReplace
	OpOctal
	OpBksp
)

type Button struct {
	Type OpType
	ValA uint64
	StrA string
	StrB string
}

func parseButtons(input string) []Button {
	re := regexp.MustCompile(`\[([^\]]+)\]`)
	matches := re.FindAllStringSubmatch(input, -1)
	buttons := make([]Button, 0, len(matches))

	for _, m := range matches {
		label := m[1]
		switch {
			case label == "oct":
				buttons = append(buttons, Button{Type: OpOctal})
			case label == "bksp":
				buttons = append(buttons, Button{Type: OpBksp})
			case strings.HasPrefix(label, "*"):
				val, _ := strconv.ParseUint(label[1:], 10, 64)
				buttons = append(buttons, Button{Type: OpMul, ValA: val})
			case strings.HasPrefix(label, "/"):
				val, _ := strconv.ParseUint(label[1:], 10, 64)
				buttons = append(buttons, Button{Type: OpDiv, ValA: val})
			case strings.Contains(label, "->"):
				parts := strings.SplitN(label, "->", 2)
				buttons =  append(buttons, Button{Type: OpReplace, StrA: parts[0], StrB: parts[1]})
			default: 
				val, _ := strconv.ParseUint(label, 10, 64)
				buttons =  append(buttons, Button{Type: OpAppend, ValA: val, StrA: label})
		}
	}
	return buttons
}

func applyButton(num uint64, btn Button) uint64 {
	switch btn.Type {
		case OpAppend:
			if num == 0 {
				return btn.ValA
			}
			res, _ := strconv.ParseUint(strconv.FormatUint(num, 10)+btn.StrA, 10, 64)
			return res
		case OpMul:
			return num * btn.ValA
		case OpDiv:
			return num / btn.ValA
		case OpReplace:
			s := strconv.FormatUint(num, 10)
			if !strings.Contains(s, btn.StrA) {
				return num
			}
			replaced := strings.ReplaceAll(s, btn.StrA, btn.StrB)
			res, _ := strconv.ParseUint(replaced, 10, 64)
			return res
		case OpOctal:
			if num < 8 {
				return num
			}
			octStr := strconv.FormatUint(num, 8)
			res, _ := strconv.ParseUint(octStr, 10, 64)
			return res
		case OpBksp:
			return num / 10
		default:
			return num
	}
}

func sumReachableNumbers(buttons []Button, maxPresses int) uint64 {
	visited := map[uint64]struct{}{0: {}}
	currentLevel := []uint64{0}

	for press := 1; press <= maxPresses; press++ {
		var nextLevel []uint64

		for _, num := range currentLevel {
			for _, btn :=range buttons {
				// pruning rules
				if num == 0 && (btn.Type == OpMul || btn.Type == OpDiv || btn.Type == OpOctal || btn.Type == OpBksp) {
					continue
				}
				if btn.Type == OpReplace && btn.StrA == btn.StrB {
					continue
				}
				
				nextNum := applyButton(num, btn)
				if _, seen := visited[nextNum]; !seen {
					visited[nextNum] = struct {}{}
					if press < maxPresses {
						nextLevel = append(nextLevel, nextNum)
					}
				}
			}
		}

		if len(nextLevel) == 0 {
			break
		}
		currentLevel = nextLevel
	}

	var total uint64
	for num := range visited {
		total += num
	}
	return total
}

func main() {
	var data []byte
	var err error

	if len(os.Args) > 1 {
		data, err = os.ReadFile(os.Args[1])
		if err != nil {
			fmt.Fprintf(os.Stderr, "Error reading file: %v\n", err)
			os.Exit(1)
		}
	} else {
		data, err = io.ReadAll(os.Stdin)
		if err != nil {
			fmt.Fprintf(os.Stderr, "Error reading stdin: %v\n", err)
			os.Exit(1)
		}
	}

	buttons := parseButtons(string(data))
	fmt.Println(sumReachableNumbers(buttons, 3))
}
