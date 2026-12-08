require 'set'

# Basic positions structure (u = across, v = down)
Pos = Struct.new(:u, :v) do
  def +(other)
    Pos.new(u + other.u, v + other.v)
  end

  def -(other)
    Pos.new(u - other.u, v - other.v)
  end
end

# Build the neighborhood map
links = Hash.new { |h, k| h[k] = Set.new }

$stdin.readlines(chomp: true).each do |line|
  next if line.empty?

  id, list = line.split('-')
  id = id.strip
  list.split(',').each do |nb|
    nb = nb.strip
    links[id] << nb
    links[nb] << id
  end
end

# Helper to walk in a straight line across a row or down a column
def walk_line(links, map, prev, curr, step)
  loop do
    nxt = links[curr].find { |c| c != prev && (links[c] & links[prev]).size == 1 }
    break unless nxt

    map[nxt] = map[curr] + step
    prev, curr = curr, nxt
  end
end

# Create the matrix starting form any corner
corner = links.keys.find { |k| links[k].size == 2 }
right_nb, down_nb = links[corner].to_a

right = Pos.new(1, 0)
down  = Pos.new(0, 1)

map = {
  corner   => Pos.new(0, 0),
  right_nb => right,
  down_nb  => down
}

# Build the top border, then walk straight down each column
walk_line(links, map, corner, right_nb, right)

top_row = map.select { |_, pt| pt.v == 0 }.keys
top_row.each do |top_id|
  below_id = links[top_id].find { |c| !map.key?(c) }
  map[below_id] = map[top_id] + down
  walk_line(links, map, top_id, below_id, down)
end

# Direction converter using the 3 anchor clues
p1, p2, p3 = map['1'], map['2'], map['3']

# Calculate steps from anchor 1 to anchors 2 and 3
u2, v2 = (p2 - p1).u, (p2 - p1).v
u3, v3 = (p3 - p1).u, (p3 - p1).v

# Real map coordinates from the puzzle
ax1, ay1 = 47, 30
ax2, ay2 = 29, 59
ax3, ay3 = 56, 35

# Real map steps from anchor 1 to anchors 2 and 3
dx2, dy2 = ax2 - ax1, ay2 - ay1
dx3, dy3 = ax3 - ax1, ay3 - ay1

# Use Cramer's Rule to calculate direction weights
det = (u2 * v3) - (v2 * u3)

x_from_u = (dx2 * v3 - v2 * dx3) / det
x_from_v = (u2 * dx3 - dx2 * u3) / det
y_from_u = (dy2 * v3 - v2 * dy3) / det
y_from_v = (u2 * dy3 - dy2 * u3) / det

# Calculate piece 2026 offset into real map coordinates
off = map['2026'] - p1

final_x = ax1 + (x_from_u * off.u) + (x_from_v * off.v)
final_y = ay1 + (y_from_u * off.u) + (y_from_v * off.v)

puts "#{final_x},#{final_y}"
