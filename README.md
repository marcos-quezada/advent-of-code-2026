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

## Development Workflow

1. Create a worktree for the day: `gwt add day<N> main`
2. Navigate to `src/day<N>/`
3. Download puzzle input and save as `input.txt`
4. Add example from problem description as `example.txt`
5. Write solutions as `pt1.<ext>` and `pt2.<ext>`
6. Test with `make day<N>-example` and `make day<N>`
7. Commit when each part is working
8. Update the table above with language choice and notes

## Per-Day Documentation

Each day gets a `NOTES.md` in its directory for:
- Problem summary
- Approach and key insights
- Edge cases encountered
- Performance notes (after part 2 is solved)

Create one as needed: `src/day<N>/NOTES.md`
