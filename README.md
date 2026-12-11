# Advent of Code 2026

Multi-language solutions to Advent of Code 2026. Each day can use a different language based on the problem's requirements.

## Structure

```
src/
├── day1/
│   ├── pt1.<ext>      (solution for part 1)
│   ├── pt2.<ext>      (solution for part 2)
│   ├── input.txt      (puzzle input)
│   └── example.txt    (sample from problem description)
├── day2/
│   └── ...
└── ...
```

Language choice per day is documented below.

## Running Solutions

```bash
# Run both parts of a day with the main input
make day1

# Run with example input instead
make day1-example

# Run only part 1 or part 2
make day1-pt1
make day1-pt2

# Run all solved days
make all

# See available targets
make help
```

## Language Choices per Day

| Day | Language | Algorithm Notes | Optimizations |
|-----|----------|-----------------|---|
| 1 | Rust | Frequency counting of 3-digit IDs with array lookup, track top/bottom 3 inline, multiply | Array instead of HashMap (O(1) indexing vs hash lookup); skip string allocations; larger BufReader buffer (65KB); unstable sort for final collection |
| 2 | Ruby | Part 1: 6×6 lookup table for waypoint distances, simulate robot. Part 2: mathematical reduction of greedy rearrangement (6N - backward penalty) | O(N) formula approach vs O(N²) simulation; no optimization needed |
| 3 | Ruby | Part 1: grid-aligned squares via corner detection. Part 2: rotated squares via 2D rotation geometry | Sparse tree indexing for fast corner lookup; O(trees²) is optimal |
| 4 | Ruby | Barcode seed minimization: test lengths, detect conflicts via divisor banning. Part 1: sum per-barcode seeds. Part 2: single giant concatenated barcode | Divisor pre-detection eliminates impossible lengths; skip empty lines in input |
| 5 | Go | BFS state exploration of microwave buttons. Part 1: 3-layer bounded search. Part 2: unbounded with 4-digit screen cap | Array-backed visited set for O(1) lookup; pruning rules skip guaranteed no-ops |
| 6 | Ruby | Graph structure navigation. Part 1: L-shaped walk from corner to center. Part 2: Cramer's rule coordinate transformation | Grid properties exploited (degree sequence); anchor-based linear system solving |
| 7 | Ruby | Coordinate resolution. Part 1: recursive DAG resolution with memoization. Part 2: circular dependencies via Gaussian elimination | Dead-end variable pruning; floating-point arithmetic rounded to integers |
| 8 | Go | String extension via recursive backward tracing. Part 1: position lookup in extended string. Part 2: massive positions (10^14+) via int64 | Quadratic formula for step calculation; floating-point safeguards; O(√pos) recursion depth |
| 9 | Go | Circuit board trace deduction. Part 1: local constraint propagation. Part 2: MRV backtracking with premature loop detection | Bit masks for directions; most-constrained variable heuristic; early termination on invalid loops |

## Per-Day Documentation

Each day includes a `NOTES.md` file documenting:
- Problem summary and approach
- Key insights and design decisions
- Edge cases and optimizations
- Performance analysis (time/space complexity)

Location: `src/day<N>/NOTES.md`
