colors = %w[r o y g b v]
distance = Hash.new { |h, k| h[k] = {} }

colors.each_with_index do |from_color, from_idx|
  colors.each_with_index do |to_color, to_idx|
    distance[from_color][to_color] = if from_color == to_color
                                       6
                                     else
                                       (to_idx - from_idx) % 6
                                     end
  end
end

program = $stdin.read.strip

current_color = 'r'
total_distance = 0

program.each_char do |instruction|
  total_distance += distance[current_color][instruction]
  current_color = instruction
end

puts total_distance
