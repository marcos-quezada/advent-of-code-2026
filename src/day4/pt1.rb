def find_shortest_seed_length(text)
  known = []
  seen_colors = {}

  text.each_byte.with_index do |b, i|
    next if b == 63 # ASCII '?'
    known << [i, b]
    seen_colors[b] = true
  end

  # Instant exit for 0 or 1 known characters
  return 1 if known.size <= 1

  min_len = seen_colors.size
  max_len = text.length 

  # Sieve out impossible lengths via divisors of conflict distances
  banned = Array.new(max_len + 1, false)
  known.each_with_index do |(idx_a, char_a), a|
    limit = [known.size - 1, a + 50].min
    ((a + 1)..limit).each do |b|
      idx_b, char_b = known[b]
      next if char_a == char_b

      dist = idx_b - idx_a
      (1..Integer.sqrt(dist)).each do |d|
        next unless (dist % d).zero?
        banned[d] = true if d <= max_len
        pair = dist / d
        banned[pair] = true if pair <= max_len
      end
    end
  end

  # Test surviving candidate lengths from smallest to largest
  (min_len..max_len).each do |len|
    next if banned[len]

    slots = Array.new(len)
    valid = true

    known.each do |idx, char|
      slot = idx % len
      if slots[slot].nil?
        slots[slot] = char
      elsif slots[slot] != char
        valid = false
        break
      end
    end

    return len if valid
  end

  max_len
end

total = $stdin.readlines(chomp: true).reject { |line| line.empty? }.sum { |line| find_shortest_seed_length(line) }
puts total

