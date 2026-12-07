# Day 5: Rhythmic Factory

## Problem

A fancy microwave with unusual buttons. Starting from 0, find all numbers reachable using button presses.

Part 1: Sum all distinct numbers reachable in ≤3 presses.
Part 2: Sum all distinct numbers reachable with unlimited presses (screen capped at 4 digits: 0-9999).

## Approach

**Core Algorithm: Breadth-First Search (BFS)**

Explore states (displayed numbers) layer by layer:
1. Start from state 0
2. For each state, apply all buttons to generate next states
3. Track all visited states globally
4. Part 1: explore 3 layers, then halt
5. Part 2: continue until no new states discovered (fixed-point reached)

**Button Types:**
- `[A]`: append digit A (special case: 0 becomes A)
- `[*A]`: multiply by A
- `[/A]`: divide by A (integer division)
- `[A->B]`: replace all A digits with B
- `[oct]`: convert to octal representation
- `[bksp]`: remove rightmost digit (1+ only)

**Pruning Rules:**
- Multiply/divide/octal/backspace on 0 → no-ops
- Octal on 0-7 → no-ops (num < 8)
- Replace where A==B → no-op
- Part 2: skip results > 9999

## Key Insights

1. **Part 1 is bounded exploration.** Fixed 3 layers guarantees termination and correctness.

2. **Part 2 requires fixed-point detection.** With no layer limit, algorithm terminates when queue exhaustion means no new numbers reachable. Array-backed visited set (bool[10000]) is more efficient than map for small bounded space.

3. **BFS correctness.** Global visited tracking ensures each distinct number counted once, regardless of paths to reach it.

4. **Parsing robustness.** Regex `\[([^\]]+)\]` captures any button label; switch statement dispatches by type.

## Complexity

| Part | Algorithm | Time | Space |
|------|-----------|------|-------|
| 1 | BFS, 3 layers | O(B × S³) avg | O(S) visited |
| 2 | BFS, unbounded | O(B × S) | O(10000) array |

B = button count, S = average states per layer. Part 2 bounded by screen limit (10000 states max).

## Results

- Part 1: Sum of all reachable numbers in 3 presses
- Part 2: Sum of all reachable numbers (4-digit bounded space)

## Edge Cases

- **Zero handling:** Append on 0 replaces (doesn't concatenate)
- **Octal edge:** Only applies to num ≥ 8
- **Screen cap:** Part 2 silently ignores operations exceeding 9999
- **Queue termination:** Part 2 halts when queue processed with no additions
