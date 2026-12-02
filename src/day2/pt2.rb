program = $stdin.read.strip

# Greedy strategy reduces to: total distance = 6N - penalty
# where penalty is the backward distance from red to the furthest present color
#
# Reasoning:
# 1. Under greedy rules, all duplicates of current color (distance=6) exhaust before switching
# 2. When switching, next color is always the furthest backward in ring (r->v->b->g->y->o)
# 3. Penalties telescope: sum of (6 - dist) for each step = single backward distance value
# 4. Therefore: total = program.length * 6 - (backward distance from r to furthest color)

penalty = %w[o y g b v].each_with_index do |color, idx|
  break 5 - idx if program.include?(color)
end || 0

puts (program.length * 6) - penalty
