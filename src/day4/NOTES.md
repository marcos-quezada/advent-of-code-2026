# Day 4: Perilous Pier

## Problem

Given damaged barcodes with illegible positions (marked `?`), find the shortest repeating seed sequence that, when cycled to barcode length, produces all known colors at their correct positions.

Part 1: Sum seed lengths for individual barcodes.
Part 2: Concatenate all barcodes into one giant barcode; find its seed length.

## Approach

**Core Algorithm:**

For each barcode, test seed lengths L from 1 to barcode length:
1. For each known position `i` with color `c`, compute slot `i mod L`
2. Place color `c` in that slot of the seed
3. If two positions map to the same slot with different colors → conflict → length invalid
4. Return first valid length found

**Optimization: Conflict Pre-detection**

Before testing lengths, identify impossible lengths via divisor banning:
- If two known positions at `i` and `j` have different colors, seed length L cannot divide `(j - i)`
- Reason: dividing distance means same seed slot, but need different colors
- Pre-compute all divisors of conflict distances; ban them

This reduces iteration from O(barcode_length²) to O(barcode_length) in typical cases.

## Key Insights

1. **Empty lines matter.** Input contained trailing empty line; must filter with `.reject { |line| line.empty? }`

2. **Minimum length is 1.** Even fully-illegal barcodes (all `?`) return seed length 1.

3. **Part 2 is straightforward.** Concatenate all barcodes (removing newlines), apply same algorithm. Seed length jumps dramatically for giant barcode due to more known positions creating conflicts.

## Complexity

| Part | Algorithm | Time | Space |
|------|-----------|------|-------|
| 1 | Test each length, check conflicts | O(n × L²) avg, O(n) with banning | O(L) |
| 2 | Same algorithm, single giant barcode | O(L²) for giant | O(L) |

L = max barcode/giant length (~1M+ for Part 2), but banning drastically reduces effective iterations.

## Results

- Part 1: 8126 (sum of 3965 individual barcode seed lengths)
- Part 2: 1746 (seed length for concatenated giant barcode)

## Edge Cases

- **All wildcards:** Return 1 (any single color works)
- **Trailing wildcards:** Correctly handled; max_len = barcode.length
- **Empty lines:** Must be filtered before processing
