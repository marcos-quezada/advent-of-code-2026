require 'set'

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

deg_counts = links.values.map(&:size).group_by(&:itself).transform_values(&:size)
warn "Total nodes: #{links.size}, Degree counts: #{deg_counts.inspect}"

m = Integer.sqrt(links.size)
half = m / 2
warn "Grid M=#{m}, half=#{half}"

if half == 0
  puts links.keys.first
  exit
end

prev = links.keys.find { |k| links[k].size == 2 }
warn "Corner: #{prev.inspect}"
curr = links[prev].first

(half - 1).times do |i|
  nxt = links[curr].find { |c| c != prev && links[c].size <= 3 }
  warn "Edge step #{i + 1}: #{curr} -> #{nxt.inspect}"
  prev, curr = curr, nxt
end

inward = links[curr].find { |c| links[c].size == 4 }
warn "Midpoint: #{curr}, turning inward to: #{inward.inspect}"
prev, curr = curr, inward

(half - 1).times do |i|
  nxt = links[curr].find { |c| c != prev && (links[c] & links[prev]).size == 1 }
  warn "Inward step #{i + 1}: #{curr} -> #{nxt.inspect}"
  prev, curr = curr, nxt
end

puts curr
