# Day 2: Waypoint Navigation

## Problem Summary

Robot follows a repeating pattern of 6 color waypoints (roygbv). Part 1: simulate robot following a program, calculate total distance. Part 2: rearrange program colors to maximize distance traveled by greedily picking the furthest waypoint at each step.

## Part 1: Straightforward Simulation

Precompute 6×6 lookup table of distances between all color pairs. Simulate robot step-by-step, accumulating distance.

## Part 2: Greedy Rearrangement Reduces to a Formula

**Key Insight:** The greedy algorithm (always pick the furthest remaining color) has an elegant mathematical reduction that eliminates simulation entirely.

### Derivation

1. **Baseline Maximum:** With N instructions, if every move traveled distance 6 (same color duplicates), total would be `6N`.

2. **Why Greedy Always Uses Distance 6 First:** Under the greedy rule, the robot always picks the color that maximizes distance from its current position. When on a color with remaining copies, that distance is 6 (itself). Therefore, all duplicates of a color are exhausted before the robot switches to a different color.

3. **Switching Pattern:** Once a color is exhausted, the robot picks the next available color. Due to the ring structure (r → o → y → g → b → v → r), when stepping backward from red, the distances are deterministic:
   - v = 1 step backward
   - b = 2 steps backward
   - g = 3 steps backward
   - y = 4 steps backward
   - o = 5 steps backward

4. **Penalty Telescoping:** Every instruction contributes 6 minus its actual distance. When a color switch occurs, we "lose" distance from the theoretical maximum:
   - Switching from r to o: lose (6 - 5) = 1
   - Switching from r to y: lose (6 - 4) = 2
   - etc.
   
   Because switches follow a monotonic backward path around the ring, all individual penalties sum to a single value: the backward distance from red to the **furthest present color** in the input.

5. **Formula:**
   ```
   total_distance = (program.length * 6) - (backward_distance_from_r_to_furthest_color)
   ```

### Example: `rybryb`

Colors present: r, y, b
Furthest from r (backward): b at distance 2
Total = 6 × 6 - 2 = 36 - 4 = **32** ✓

(The loss of 4 accounts for the two transitions: r→b when b first needed, and r→y when only y remained, losing 1+1 each time the greedy strategy forced a backward step.)

### Complexity

- **Time:** O(N) — scan input once to find furthest present color
- **Space:** O(1) — no data structures needed
- **vs Simulation:** O(N²) time, O(N) space for frequency counting + greedy loop

---

## Code Implementation

The formula is encoded in `pt2.rb`: iterate through colors in reverse ring order, break on the first present color, capture its distance value.

Both approaches (simulation and formula) produce identical results; the formula is an optimization that reduces a complex greedy problem to its closed-form solution.
