package main

import (
	"bufio"
	"fmt"
	"os"
)

// direction bitmasks
const (
	DirUp		uint8 = 1 << iota // 0001 (1)
	DirDown										// 0010 (2)
	DirLeft										// 0100 (4)
	DirRight									// 1000 (8)
)

type PipeDef struct {
	Char			byte
	Mask			uint8
	PrintTime int
}

// lookup table for all six valid pipe shapes
var Pipes = []PipeDef{
	{Char: '|', Mask: DirUp | DirDown, PrintTime: 2},
	{Char: '-', Mask: DirLeft | DirRight, PrintTime: 3},
	{Char: 'F', Mask: DirDown | DirRight, PrintTime: 5},
	{Char: '7', Mask: DirDown | DirLeft, PrintTime: 7},
	{Char: 'L', Mask: DirUp | DirRight, PrintTime: 11},
	{Char: 'J', Mask: DirUp | DirLeft, PrintTime: 13},
}

// lookup for pipe character
var pipeMask [256]uint8
var pipeTime [256]int

func init() {
	for _, p := range Pipes {
		pipeMask[p.Char] = p.Mask
		pipeTime[p.Char] = p.PrintTime
	}
}



type dirStep struct {
	bit			 uint8
	opposite uint8
	dr, dc	 int
}

var dirs = []dirStep{
	{bit: DirUp, opposite: DirDown, dr: -1, dc: 0},
	{bit: DirDown, opposite: DirUp, dr: 1, dc: 0},
	{bit: DirLeft, opposite: DirRight, dr: 0, dc: -1},
	{bit: DirRight, opposite: DirLeft, dr: 0, dc: 1},
}

// deduceTile inspects the 4 neighbors of '.' at (r,c)
// returens the deduced pipe vyte if unique, or '.' if still unknown
func deduceTile(grid [][]byte, r, c int) byte {
	rows, cols := len(grid), len(grid[0])
	var mustConnect, cannotConnect uint8

	for _, d := range dirs {
		nr, nc := r+d.dr, c+d.dc

		// out of bounds or '#' in this direction
		if nr < 0 || nr >= rows || nc < 0 || nc >= cols|| grid[nr][nc] == '#' {
			cannotConnect |= d.bit
			continue
		}

		// if the neighbor is a known pipe, check if it connects back to (r, c)
		nMask := pipeMask[grid[nr][nc]]
		if nMask != 0 {
			if (nMask & d.opposite) != 0{
				mustConnect |= d.bit
			} else {
				cannotConnect |= d.bit
			}
		}
	}

	var matched byte
	matchCount := 0

	for _, p := range Pipes {
		if (p.Mask&mustConnect) == mustConnect && (p.Mask&cannotConnect) == 0 {
			matched = p.Char
			matchCount++
		}
	}

	if matchCount == 1 {
		return matched
	}
	return '.'
}

// validCandidates returns all pipe characters that satisfy (r, c) neighboring constraints
func validCandidates(grid [][]byte, r, c int) []byte {
	rows, cols := len(grid), len(grid[0])
	var mustConnect, cannotConnect uint8

	for _, d := range dirs {
		nr, nc := r+d.dr, c+d.dc
		if nr < 0 || nr >= rows || nc < 0 || nc >= cols || grid[nr][nc] == '#' {
			cannotConnect |= d.bit
			continue
		}

		nMask := pipeMask[grid[nr][nc]]
		if nMask != 0 {
			if (nMask & d.opposite) != 0 {
				mustConnect |= d.bit
			} else {
				cannotConnect |= d.bit
			}
		}
	}

	var candidates []byte
	for _, p := range Pipes {
		if (p.Mask&mustConnect) == mustConnect && (p.Mask&cannotConnect) == 0 {
			candidates = append(candidates, p.Char)
		}
	}

	return candidates
}

// hasPrematureLoop traces the wire passing through (startR, startC)
// if it forms a closed loop smaller than `totalPipes`, returns true
func hasPrematureLoop(grid [][]byte, startR, startC, totalPipes int) bool {
	mask := pipeMask[grid[startR][startC]]
	if mask == 0 {
		return false
	}

	// pick one of the two ongoing directions from (startR, startC)
	var prevDir uint8
	var r, c int
	for _, d := range dirs {
		if (mask & d.bit) != 0 {
			prevDir = d.opposite
			r, c = startR+d.dr, startC+d.dc
			break
		}
	}

	steps := 1
	for {
		// Reached an open end '.'
		curMask := pipeMask[grid[r][c]]
		if curMask == 0 {
			return false
		}

		steps++
		if r == startR && c == startC {
			// closed loop. Valid only if it includes every pipe on the board
			return steps-1 < totalPipes
		}

		// step to the other end of the current pipe
		for _, d := range dirs {
			if d.bit != prevDir && (curMask&d.bit) != 0 {
				prevDir = d.opposite
				r += d.dr
				c += d.dc
				break
			}
		}
	}
}

// cloneGrid creates a copy of the 2D byte board for backtracking
func cloneGrid(grid [][]byte) [][]byte {
	cp := make([][]byte, len(grid))
	for r, row := range grid {
		cp[r] = make([]byte, len(row))
		copy(cp[r], row)
	}
	return cp
}

// propagateAndPickBest fills all forced '.' cells and checks for early mini loops
// returns (bestR, bestC, bestCandidates, contradiction)
// If no '.' cells remain and there is no contradiction, bestR will be -1 (solved!)
func propagateAndPickBest(grid [][]byte, totalPipes int) (int, int, []byte, bool) {
	rows, cols := len(grid), len(grid[0])

	for {
		changed := false
		bestR, bestC := -1, -1
		var bestCands []byte

		for r := 0; r < rows; r++ {
			for c := 0; c < cols; c++{
				if grid[r][c] != '.' {
					continue
				}

				cands := validCandidates(grid, r, c)
				if len(cands) == 0 {
					// dead end
					return -1, -1, nil, true
				}

				if len(cands) == 1 {
					// lock it and verify it doesn't close a mini loop
					grid[r][c] = cands[0]
					if hasPrematureLoop(grid, r, c, totalPipes) {
						return -1, -1, nil, true
					}
					changed = true
				} else if bestR == -1 || len(cands) < len(bestCands) {
					// find most constrained '.' cell for branching
					bestR, bestC = r, c
					bestCands = cands
				}
			}
		}

		if !changed {
			return bestR, bestC, bestCands, false
		}
	}
}

var searchBranches int

// solveCircuit searches for a full board single loop using MRV backtracking and propagation
func solveCircuit(grid [][]byte, totalPipes int) [][]byte {
	bestR, bestC, cands, contradiction := propagateAndPickBest(grid, totalPipes)
	if contradiction {
		return nil
	}
	if bestR == -1 {
		// all '.' solved with zero contradictions
		return grid
	}

	// branch on the most constrained cell (bestR, bestC)
	for _, pipeChar := range cands {
		searchBranches++
		nextGrid := cloneGrid(grid)
		nextGrid[bestR][bestC] = pipeChar

		if hasPrematureLoop(nextGrid, bestR, bestC, totalPipes) {
			continue
		}

		if solved := solveCircuit(nextGrid, totalPipes); solved != nil {
			return solved
		}
	}

	return nil
}

// readBoard parses stdin into a mutable 2D byte grid
func readBoard() [][]byte {
	var grid [][]byte
	scanner := bufio.NewScanner(os.Stdin)
	for scanner.Scan() {
		line := scanner.Text()
		if len(line) == 0 {
			continue
		}
		// copy into a mutable byte slice
		row := make([]byte, len(line))
		copy(row, line)
		grid = append(grid, row)
	}
	return grid
}

// printBoard prints the current grid stderr, highlight newly repaired tiles
func printBoard(title string, grid [][]byte, highlight [][]bool) {
	fmt.Fprintf(os.Stderr, "\n--- %s (%dx%d) ---\n", title, len(grid), len(grid[0]))
	for r, row := range grid {
		for c, cell := range row {
			if highlight != nil && highlight[r][c] {
				fmt.Fprintf(os.Stderr, "\033[1;32m%c\033[0m", cell)
			} else {
				fmt.Fprintf(os.Stderr, "%c", cell)
			}
		}
		fmt.Fprintln(os.Stderr)
	}
}

// repairBoard repeatedily deduce '.' tiles until no further progress is possible
func repairBoard(grid [][]byte, verbose bool) int {
	rows, cols := len(grid), len(grid[0])
	pass := 0
	totalRepaired := 0

	for {
		pass++
		repairedInPass := 0
		var justFixed [][]bool
		if verbose {
			justFixed = make([][]bool, rows)
			for r := range justFixed {
				justFixed[r] =  make([]bool, cols)
			}
		}

		for r := 0; r < rows; r++ {
			for c := 0; c < cols; c++ {
				if grid[r][c] != '.' {
					continue
				}

				deduced := deduceTile(grid, r, c)
				if deduced != '.' {
					grid[r][c] = deduced
					repairedInPass++
					if verbose {
						justFixed[r][c] = true
					}
				}
			}
		}

		if repairedInPass == 0 {
			fmt.Fprintf(os.Stderr, "\n Pass %d: 0 tiles deduced - propagation converged!\n", pass)
			break
		}

		totalRepaired += repairedInPass
		if verbose {
			printBoard(fmt.Sprintf("Pass %d (+%d tiles repaired", pass, repairedInPass), grid, justFixed)
		}
	}

	return totalRepaired
}

// calculatePrintTime sums baseTime * (1 + r + 1000*c) for all known pipes on the grid
func calculatePrintTime(grid [][]byte) (totalTime int, unresolvedCount int) {
	for r, row := range grid {
		for c, cell := range row {
			if cell == '.' {
				unresolvedCount++
				continue
			}

			base := pipeTime[cell]
			if base > 0 {
				positionFactor := 1 + r + (1000 * c)
				totalTime += base * positionFactor
			}
		}
	}
	return totalTime, unresolvedCount
}

func main() {
	grid := readBoard()
	if len(grid) == 0 {
		fmt.Fprintln(os.Stderr, "Error: empty input")
		os.Exit(1)
	}

	rows, cols := len(grid), len(grid[0])
	totalPipes := 0
	wasDamaged := make([][]bool, rows)

	for r := 0; r < rows; r++ {
		wasDamaged[r] = make([]bool, cols)
		for c := 0; c < cols; c++ {
			if grid[r][c] != '#' {
				totalPipes++
			}
			if grid[r][c] == '.' {
				wasDamaged[r][c] = true
			}
		}
	}

	verbose := len(grid) <= 25
	if verbose {
		printBoard("Initial Damaged Mainboard", grid, nil)
	}

	fmt.Fprintf(os.Stderr, "Searching for single closed loops accross %d trace tiles...\n", totalPipes)
	solved := solveCircuit(grid, totalPipes)
	if solved == nil {
		fmt.Fprintln(os.Stderr, "Error: no valid single closed loop found!")
		os.Exit(1)
	}

	if verbose {
		printBoard("Fully repaired mainboard", solved, wasDamaged)
	}

	totalTime, unresolved := calculatePrintTime(solved)
	fmt.Fprintf(os.Stderr, "Solved in %d branches | Unresolved '.' remaining: %d\n", searchBranches, unresolved)
	fmt.Println(totalTime)
}
