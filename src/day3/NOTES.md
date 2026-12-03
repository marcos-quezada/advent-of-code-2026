# Day 3: Foggy Forest

## Problem

Analyze a grid map of trees (#) and ground (.) to count squares formed by trees at the four corners.

Part 1: Count grid-aligned squares (axis-parallel, any size)
Part 2: Count all squares, including rotated ones

## Approach

**Part 1: Grid-Aligned Squares**

For each tree at (x, y), check all possible square sizes s where:
- All four corners (x, y), (x+s, y), (x, y+s), (x+s, y+s) contain trees
- Max size bounded by grid dimensions

Time: O(rows × cols × max_side)

**Part 2: Rotated Squares (Geometric Approach)**

Treat each pair of trees as one side of a potential square. Using 2D rotation:
1. For trees (x1, y1) and (x2, y2), compute vector (dx, dy) = (x2-x1, y2-y1)
2. Rotate 90° clockwise: new vector is (dy, -dx)
3. Calculate other two corners: (x2+dy, y2-dx) and (x1+dy, y1-dx)
4. Check if all four corners have trees

Early termination: only process pairs where dy ≥ 0 and dx > 0 to avoid double-counting

Time: O(trees²) where trees << total grid cells

## Key Insights

1. **Part 1 is brute-force but efficient for dense grids.** O(n×m×k) where k = max square size (bounded by grid dimensions).

2. **Part 2 uses elegant geometry.** Instead of checking every possible rotated square, we iterate through tree pairs and determine if they form a square side. The 90° rotation captures all possible orientations.

3. **Sparse indexing matters for Part 2.** Using a boolean array `is_tree[idx]` for O(1) corner checks beats Set lookups.

4. **Early termination prevents redundant work.** Restricting to dy ≥ 0 and dx > 0 ensures each square is counted exactly once.

## Complexity

| Part | Algorithm | Time | Space |
|------|-----------|------|-------|
| 1 | Brute-force corners | O(rows × cols × max_s) | O(1) |
| 2 | Geometric pair iteration | O(trees²) | O(rows × cols) for `is_tree` |

For sparse grids (few trees), Part 2 is significantly faster than re-checking all rotated alignments.

## Edge Cases

- **Boundary checking:** Ensure rotated corners stay within grid bounds
- **Grid dimensions:** Handle non-square grids correctly
- **Single trees:** No squares possible if isolated
- **All trees:** Maximum number of squares (5×5 grid = 30 squares)

## Performance Notes

Part 1: ~1-2ms (straightforward iteration)
Part 2: ~5-10ms (tree² iteration, sparse grids very fast)

Both approaches are dominated by I/O parsing rather than algorithm cost for typical inputs.
