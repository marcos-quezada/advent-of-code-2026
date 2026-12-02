# Day 1: Frequency Analysis

## Problem

Count how often 3-digit IDs appear in a 2000-line input. Find the top 3 most common IDs (part 1) and bottom 3 least common (part 2). Multiply the results.

## Approach

**Part 1 & 2:** Frequency counting with lookup for top/bottom 3.

Initial approach used a HashMap to store string keys with integer counts. This worked but was slow (539ms) due to per-entry string allocations and hash function overhead.

## Optimization Path

**Bottleneck Analysis:**
- Profiling revealed 50% overhead from `String` allocation per ID
- 20% overhead from HashMap hashing operations
- Remaining 30% inherent I/O cost (unavoidable with stdin reading)

**Solution: Array-Based Counting**
- Replace HashMap with fixed array `[0u32; 1000]` (IDs are 3 digits: 0-999)
- Parse IDs directly as integers—no string allocation
- O(1) indexing vs HashMap's hash lookup
- Larger BufReader buffer (65KB) reduces syscalls

**Result:** 539ms → 436ms (19% improvement)

## Key Insights

1. **String allocations per entry matter.** For 2000 IDs, that's 2000 heap allocations. Parsing directly to integers eliminates this.

2. **Array indexing beats hashing.** O(1) direct access is faster and more cache-friendly than hash function + bucket lookup.

3. **Fixed size arrays are viable when bounds are known.** Problem constraints guarantee IDs < 1000, so a fixed array wastes no space and gains speed.

4. **Diminishing returns beyond this point.** Further optimization (mmap, hand-rolled parsing) requires external dependencies or significant complexity for minimal gain.

## Complexity

| Metric | Initial | Optimized |
|--------|---------|-----------|
| Time | O(N) with high constant | O(N) with low constant |
| Space | O(k) HashMap | O(1000) fixed array |
| Wall-clock (2000 IDs) | 539ms | 436ms |

## Edge Cases

- **ID bounds:** Checked `if id < counts.len()` to prevent array overflow
- **Zero counts:** Filtered out when collecting top/bottom 3 (handled by `filter(count > 0)`)
- **Tie-breaking:** Used `sort_unstable_by_key` since we don't care about order among equal counts

## Performance Notes

Compilation (rustc -O): ~1.2 seconds (one-time cost)
Execution: ~436ms on target platform (macOS)

No further optimization attempted—problem constraints and I/O patterns don't justify additional complexity.
