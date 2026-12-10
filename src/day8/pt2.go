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
func findStepAndPrevLength(pos, seedLen int64) (step int64, prevLen int64) {
	addedChars := pos -seedLen

	// Solve N*(N+1)/2 >= addedChars using the quadratic formula
	n:= int64(math.Ceil((-1.0 + math.Sqrt(float64(1+8*addedChars))) / 2.0))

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
func charAt(pos int64, seed string) byte {
	seedLen := int64(len(seed))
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

	seedMatch := regexp.MustCompile(`Seed:\s*(\S+)`).FindStringSubmatch(text)
	startMatch := regexp.MustCompile(`Password start:\s*(\d+)`).FindStringSubmatch(text)
	lengthMatch := regexp.MustCompile(`Password length:\s(\d+)`).FindStringSubmatch(text)

	seed := seedMatch[1]
	passwordStart, _ := strconv.ParseInt(startMatch[1], 10, 64)
	passwordLength, _ := strconv.Atoi(lengthMatch[1])

	passwordStart += 100000000000000

	password := make([]byte, passwordLength)
	for i := 0; i < passwordLength; i++ {
		password[i] = charAt(passwordStart+int64(i), seed)
	}

	fmt.Println(string(password))
}
