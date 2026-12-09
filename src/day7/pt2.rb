Equation = Struct.new(:weights, :tx, :ty)

# helper to print an Equation
def format_eq(eq)
  lhs = eq.weights.map do |loc, w|
    prefix = case w
             when 1.0  then '+'
             when -1.0 then '-'
             else w > 0 ? "+#{w.to_i}*" : "#{w.to_i}*"
             end
    "#{prefix}#{loc}"
  end.join(' ').sub(/^\+/, '')

  "#{lhs} = (#{eq.tx.to_i}, #{eq.ty.to_i})"
end

# parse rules into linear equations
equations = $stdin.readlines(chomp: true).map do |line|
  case line
  when /^([A-Z]+) is at (-?\d+),(-?\d+)$/
    Equation.new({ $1 => 1.0 }, $2.to_f, $3.to_f)
  when /^([A-Z]+) is ([+-]?\d+),([+-]?\d+) from ([A-Z]+)$/
    Equation.new({ $1 => 1.0, $4 => -1.0 }, $2.to_f, $3.to_f)
  when /^([A-Z]+) is between ([A-Z]+) and ([A-Z]+)$/
    Equation.new({ $1 => 2.0, $2 => -1.0, $3 => -1.0 }, 0.0, 0.0)
  end
end.compact

warn "===  #{equations.size} parsed equations ==="
equations.each_with_index { |eq, i| warn "  [#{i}] #{format_eq(eq)}" }

# filter out dead ends leaf variables except target ('X')
target = 'X'
pass = 0

warn "\n=== Filtering dead ends ==="
loop do
  pass += 1
  freq = Hash.new(0)
  equations.each { |eq| eq.weights.each_key { |loc| freq[loc] += 1 } }

  before = equations.size
  equations.reject! { |eq| eq.weights.keys.any? { |loc| loc != target && freq[loc] == 1 } }
  removed = before - equations.size

  warn "  Pass #{pass}: removed #{removed} dead-end equations (#{equations.size} remaining)"
  break if removed == 0
end

warn "\n=== #{equations.size} surviving equations ==="
equations.each_with_index { |eq, i| warn "  [#{i}] #{format_eq(eq)}" }

# build augmented matrix [vars... | tx | ty]
names   = equations.flat_map { |eq| eq.weights.keys }.uniq
col_for = names.each_with_index.to_h
x_col, y_col = names.size, names.size + 1

grid = equations.map do |eq|
  row = Array.new(names.size + 2, 0.0)
  eq.weights.each { |loc, mult| row[col_for[loc]] = mult }
  row[x_col], row[y_col] = eq.tx, eq.ty
  row
end

warn "\n=== augmented matrix (#{grid.size} rows x #{names.size} vars) ==="
grid.each_with_index do |row, r|
  non_zeros = names.each_with_index.select { |_, c| row[c] != 0 }.map { |n, c| "#{n}:#{row[c].to_i}" }.join(', ')
  warn "  Row #{r}: [#{non_zeros}] => (#{row[x_col].to_i}, #{row[y_col].to_i})"
end

# Gaussian magic elimination
pivot = 0
solved_row = {}

names.size.times do |col|
  sel = (pivot...grid.size).find { |r| grid[r][col].abs > 1e-9 }
  next unless sel

  grid[pivot], grid[sel] = grid[sel], grid[pivot]
  div = grid[pivot][col]
  (col..y_col).each { |c| grid[pivot][c] /= div }

  active_cols = (col..y_col).select { |c| grid[pivot][c].abs > 1e-9 }
  grid.each_with_index do |row, r|
    next if r == pivot || row[col].abs <= 1e-9
    scale = row[col]
    active_cols.each { |c| row[c] -= scale * grid[pivot][c] }
  end

  solved_row[col] = pivot
  pivot += 1
end

warn "\n=== #{solved_row.size} solved variables ==="
names.each_with_index do |name, col|
  next unless solved_row.key?(col)
  r = grid[solved_row[col]]
  warn "  #{name.ljust(8)} => (#{r[x_col].round}, #{r[y_col].round})"
end

row = grid[solved_row[col_for[target]]]
puts "#{row[x_col].round},#{row[y_col].round}"
