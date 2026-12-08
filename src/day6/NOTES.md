# Day 6: Obscured Airfield

## Problem

Analyze light connections to find the center node of a square grid. Then use coordinate transformation (Cramer's rule) to map grid positions to real coordinates.

Part 1: ID of the light at exact grid center.
Part 2: Real coordinates of light ID 2026 after orientation correction.

## Approach

**Part 1: L-Shaped Walk**

Navigate the grid structure using graph properties:
1. Find corner node (degree 2)
2. Walk edge boundary to midpoint: follow neighbors with degree ≤ 3
3. Turn inward at degree-4 node (first inner layer)
4. Walk inward to center, following neighbors shared with previous node

Time: O(√n) where n = grid size (41×41 grid = 1681 nodes)

**Part 2: Cramer's Rule Coordinate Mapping**

1. Walk entire grid to establish relative coordinates (u, v) for all nodes
2. Use 3 anchor nodes (1, 2, 3) with known real coordinates (47,30), (29,59), (56,35)
3. Set up linear system: [u, v] × [transformation matrix] = [x, y]
4. Solve via Cramer's rule to find scaling/rotation factors
5. Apply transformation to node 2026's offset

Time: O(n) for grid walk, O(1) for transformation

## Key Insights

1. **Grid structure exploitable.** Corner (degree 2) → edge (degree ≤ 3) → interior (degree 4). Walk pattern emerges naturally.

2. **Cramer's rule is elegant here.** Two anchor deltas fully constrain the 2D affine transformation (rotation + scaling). Three anchors provide full specification with validation.

3. **Integer arithmetic works exactly.** Puzzle guarantees divisibility; determinant divides evenly into Cramer numerators.

## Complexity

| Part | Algorithm | Time | Space |
|------|-----------|------|-------|
| 1 | L-shaped walk | O(√n) | O(n) for adjacency |
| 2 | Grid walk + Cramer | O(n) walk, O(1) transform | O(n) |

## Results

- Part 1: 1249 (center node ID)
- Part 2: 30,52 (real coordinates of node 2026)

## Edge Cases

- **Grid dimension:** Assumes odd-sized square (n×n, n odd) for unique center
- **Anchor validity:** 3 non-collinear anchors required; puzzle guarantees this
- **Integer division:** Cramer's rule guarantees exact division; no rounding needed
