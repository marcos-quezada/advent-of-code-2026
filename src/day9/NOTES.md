# Day 9: Peaceful Parlor

## Problem

Repair a damaged circuit board by deducing the shapes of damaged trace tiles (marked with '.') such that all traces form a valid connected circuit.

Part 1: Deduce as many damaged tiles as possible using local constraints, calculate print time.
Part 2: Fill all remaining damaged tiles to form exactly one closed loop, calculate total print time.

## Approach

**Pipe Representation:**
- 6 valid pipe shapes: `|`, `-`, `F`, `7`, `L`, `J`
- Each shape encodes valid direction connections as a bitmask (UP, DOWN, LEFT, RIGHT)

**Part 1: Constraint Propagation**

For each '.' tile, inspect 4 orthogonal neighbors:
1. Out-of-bounds or '#' → cannot connect in that direction
2. Known pipe with opposite direction → must connect in that direction
3. Known pipe without opposite → cannot connect in that direction

Filter 6 pipe shapes against constraints. If exactly 1 shape satisfies all constraints, lock it in.
Repeat until no more progress (fixed point reached).

Time: O(n × m × k) where n×m = grid size, k = propagation passes (typically <10)

**Part 2: MRV Backtracking with Premature Loop Detection**

Extends Part 1 with two new mechanisms:

1. **Most-Constrained Variable (MRV) Heuristic:**
   - After propagation, find '.' cell with fewest valid candidates
   - Branch on that cell first (reduces search tree exponentially)

2. **Premature Loop Detection:**
   - After assigning a pipe to '.' at (r, c), trace the wire loop starting from (r, c)
   - If loop closes before visiting all non-'#' tiles, it's invalid (mini-loop)
   - Prune that branch immediately

3. **Backtracking:**
   - Try each candidate for most-constrained cell
   - Recursively call with cloned grid
   - Return first successful solution

Time: O(branches × propagation_time). MRV + premature loop detection drastically prune search space.

## Key Insights

1. **Bit masks are elegant.** Represents directional constraints compactly. Bitwise operations make filtering fast.

2. **Constraint propagation solves most of Part 1.** Local constraints alone usually determine majority of tiles.

3. **MRV heuristic is critical for Part 2.** Without it, naive backtracking on most ambiguous cell first explodes search space.

4. **Premature loop detection is essential.** Prevents exploring branches that could never form a valid circuit.

5. **Single closed loop is the goal.** Unlike Part 1 (which allows isolated deductions), Part 2 requires all pipes connected as one giant loop.

## Complexity

| Part | Algorithm | Time | Space |
|------|-----------|------|-------|
| 1 | Constraint propagation | O(n×m×k) | O(n×m) |
| 2 | MRV backtracking + loops | O(branches × n×m) | O(n×m × branches) |

n×m = grid size, k = propagation passes, branches = search tree nodes explored.

For typical inputs, MRV + premature loop detection reduces branches to <100.

## Results

- Part 1: Sum of print times for all deduced/known pipes
- Part 2: Sum of print times after filling all '.' to form single closed loop

## Position Factor & Print Time

Position factor: `1 + row + 1000 × col`

Base print times: `|`=2, `-`=3, `F`=5, `7`=7, `L`=11, `J`=13

Print time for tile: `base × (1 + row + 1000 × col)`

## Edge Cases

- **Single-cell loops:** Technically valid but impossible (all pipes have 2 ends)
- **Disconnected fragments:** Part 2 rejects any solution with separate loops
- **Ambiguous local constraints:** Part 1 leaves unresolved; Part 2 must backtrack to resolve
- **Large boards:** MRV heuristic essential to keep search tractable
