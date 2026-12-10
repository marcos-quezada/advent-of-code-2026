# Day 8: Word Pass

## Problem

Generate a password from a seed using a string extension algorithm, then extract specific characters based on position and length parameters.

Part 1: Extract password from extended string.
Part 2: Extract password with position offset by 100000000000000.

## Approach

**String Extension Algorithm:**

On step N (1-based):
- Take N characters starting at position N
- Reverse and append to end of string
- Length after step N: L_N = L_0 + N(N+1)/2 (triangular growth)

**Key Mathematical Insight:**

For any position i beyond the seed, it traces back to a seed character via backward jumps:
1. Find which step N produced position i (solve N(N+1)/2 ≥ i - L_0)
2. Source position: source_pos = L_{N-1} + 2N - i
3. Recurse until position ≤ L_0 (seed range)

**Critical Observation:** (2N - 1) < L_{N-1} for N ≥ 2, L_0 ≥ 2. This means every character eventually traces directly to seed in O(√pos) jumps, with no string storage needed.

**Algorithm:**

```
def char_at(pos, seed):
    if pos <= len(seed):
        return seed[pos]
    
    N, L_prev = find_step_and_prev_length(pos, len(seed))
    source_pos = L_prev + 2*N - pos
    return char_at(source_pos, seed)
```

Time: O(password_length × √position)
Space: O(recursion_depth) = O(√position) ≈ O(1) in practice

## Key Insights

1. **No string storage needed.** Despite "extending" the string conceptually, we never build it. Each character lookup traces backward via arithmetic alone.

2. **Quadratic formula solves step efficiently.** Finding step N where L_{N-1} < pos ≤ L_N uses inverse of triangular number formula: N ≈ √(2×(pos - L_0)).

3. **Floating-point safeguards essential.** For massive positions (10^14+), rounding errors occur. Correct loops adjust N until inequality holds exactly.

4. **int64 required for Part 2.** Position 100000000000000 exceeds 32-bit int. Go's `ParseInt(..., 10, 64)` handles this cleanly.

5. **Recursion depth practical.** Even position 10^14 requires only ~20 jumps to reach seed, well within stack limits.

## Complexity

| Part | Algorithm | Time | Space |
|------|-----------|------|-------|
| 1 | Backward trace per char | O(pwd_len × √pos) | O(√pos) recursion |
| 2 | Same + int64 arithmetic | O(pwd_len × √pos) | O(√pos) recursion |

pwd_len = password length (8-10 chars typical)
pos = password start position (up to 10^14 in Part 2)

## Results

- Part 1: Password extracted from position `start` with length `len`
- Part 2: Password extracted from position `start + 100000000000000`

## Edge Cases

- **Massive positions:** int64 required; floating-point safeguards handle rounding
- **Deep recursion:** Depth O(√pos) but typically <20 levels even for 10^14
- **Seed boundary:** Correctly converts 1-based position to 0-based string index
- **Triangular number precision:** Quadratic formula + correction loop guarantees exact step
