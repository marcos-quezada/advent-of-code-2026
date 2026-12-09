# Day 7: Lava Flows

## Problem

Locate coordinates using three types of location rules, resolving dependencies to find target locations.

Part 1: Find SHOVEL coordinates via recursive resolution.
Part 2: Find X coordinates by solving circular dependencies as a linear system.

## Approach

**Part 1: Recursive Resolution with Memoization**

Parse three rule types:
1. FIXED: "A is at x,y" → direct coordinates
2. OFFSET: "B is dx,dy from A" → add offset to base location
3. MIDPOINT: "C is between A and B" → average two locations

Recursively resolve target by following dependency chain, caching computed coordinates. Memoization prevents recomputation and infinite loops.

Time: O(n) where n = number of rules (each resolved once)

**Part 2: Gaussian Elimination for Circular Dependencies**

Reformulate location rules as linear equations over x and y coordinates independently:
- "X at a,b" → 1×X = (a, b)
- "X is dx,dy from Y" → 1×X - 1×Y = (dx, dy)
- "X between Y,Z" → 2×X - 1×Y - 1×Z = (0, 0)

Filter dead-end variables (leaf nodes unrelated to target), build augmented matrix, solve via Gaussian elimination with partial pivoting. Handles cycles and complex webs that recursion cannot.

Time: O(n³) for Gaussian elimination (typically O(n²) for sparse systems)

## Key Insights

1. **Part 1 fails on cycles.** Recursive resolution halts if rules form dependency loops. Part 2 solves this by treating locations as variables in a linear system.

2. **Linear reformulation is elegant.** Each rule (geometric constraint) becomes an algebraic equation. Midpoint becomes "2×mid = loc1 + loc2".

3. **X and Y decouple.** System matrix is identical for both coordinates; only RHS differs. Solve once per coordinate independently.

4. **Dead-end pruning matters.** Removes irrelevant variables before Gaussian elimination, reducing matrix size and improving numerical stability.

5. **Gaussian elimination handles all cases.** Works for underdetermined systems (infinite solutions), overdetermined (inconsistent), and square systems (unique solution).

## Complexity

| Part | Algorithm | Time | Space |
|------|-----------|------|-------|
| 1 | Recursive DFS + memo | O(n) | O(n) |
| 2 | Gaussian elimination | O(n³) dense, O(n²) sparse | O(n²) |

n = number of location rules/variables

## Results

- Part 1: 10185,13797 (SHOVEL location via recursion)
- Part 2: 10292,14807 (X location via linear solver)

## Edge Cases

- **Cycles in dependencies:** Part 1 would fail; Part 2 handles via linear system
- **Floating-point arithmetic:** Gaussian elimination uses floats; final result rounded to integers
- **Dead ends:** Variables appearing in only one equation removed before solving
- **Partial information:** System may be underdetermined; Part 2 finds unique X (guaranteed by puzzle)
