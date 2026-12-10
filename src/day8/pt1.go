package main

import (
	"fmt"
	"io"
	"math"
	"os"
	"regexp"
	"strconv"
)

// findStepAndPrevLength finds the exact step N (1-based) that produced `pos`,
// along with the total string length right before step N began (L_{N-1}).
func findStepAndPrevLength(pos, seedLen int) (step int, prevLen int) {
	addedChars := pos -seedLen

	// Solve N*(N+1)/2 >= addedChars using the quadratic formula
	n:= int(math.Ceil((-1.0 + math.Sqrt(float64(1+8*addedChars))) / 2.0))

	// Safeguard against floating-point rounding on huge numbers
	for (n-1)*n/2 >= addedChars {
		n--
	}
	for n*(n+1)/2 < addedChars {
		n++
	}

	prevLen = seedLen + (n-1)*n/2
	return n, prevLen
}

// charAt returns the character at 1-based index `pos` by tracing backward to `seed`.
func charAt(pos int, seed string) byte {
	seedLen := len(seed)
	if pos <= seedLen {
		return seed[pos-1] // Convert 1-based `pos` to 0-based Go string index
	}

	step, prevLen := findStepAndPrevLength(pos, seedLen)
	sourcePos := prevLen + 2*step -pos

	return charAt(sourcePos, seed)
}

func main() {
	rawInput, err := io.ReadAll(os.Stdin)
	if err != nil {
		fmt.Fprintf(os.Stderr, "Error reading stdin: %v\n", err)
		os.Exit(1)
	}
	text := string(rawInput)

	seed := regexp.MustCompile(`Seed:\s*(\S+)`).FindStringSubmatch(text)[1]
	startStr := regexp.MustCompile(`Password start:\s*(\d+)`).FindStringSubmatch(text)[1]
	lengthStr := regexp.MustCompile(`Password length:\s(\d+)`).FindStringSubmatch(text)[1]

	passwordStart, _ := strconv.Atoi(startStr)
	passwordLength, _ := strconv.Atoi(lengthStr)

	password := make([]byte, passwordLength)
	for i := 0; i < passwordLength; i++ {
		password[i] = charAt(passwordStart+i, seed)
	}

	fmt.Println(string(password))
}
