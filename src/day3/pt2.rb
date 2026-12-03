lines = $stdin.readlines(chomp: true)
rows = lines.size
cols = lines[0].size

is_tree = Array.new(rows * cols, false)
trees = []
row_start = Array.new(rows)

lines.each_with_index do |line, x|
  row_start[x] = trees.size
  line.each_byte.with_index do |byte, y|
    if byte == 35 # ASCII for '#'
      is_tree[x * cols + y] = true
      trees << [x, y]
    end
  end
end

count = 0

trees.each do |x1, y1|
  (row_start[x1]...trees.size).each do |j|
    x2, y2 = trees[j]
    dx = x2 - x1
    dy = y2 - y1

    next unless dy >= 0 && dx > 0

    x3 = x2 + dy
    y3 = y2 - dx
    x4 = x1 + dy
    y4 = y1 - dx

    next unless x3 < rows && y3 >= 0 && y3 < cols &&
                x4 < rows && y4 >= 0 && y4 < cols

    if is_tree[x3 * cols + y3] && is_tree[x4 * cols + y4]
      count += 1
    end
  end
end

puts count
