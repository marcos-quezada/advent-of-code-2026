grid = $stdin.readlines(chomp: true)
rows, cols = grid.size, grid[0].size

total = (0...rows).sum do |x|
  (0...cols).sum do |y|
    next 0 unless grid[x][y] == '#'

    max_s = [rows - 1 - x, cols - 1 - y].min
    (1..max_s).count do |s|
      grid[x][y + s] == '#' && grid[x + s][y] == '#' && grid[x + s][y + s] == '#'
    end
  end
end

puts total
