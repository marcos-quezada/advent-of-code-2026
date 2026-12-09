# coordinates helper structure
Pos = Struct.new(:x, :y)

# rule helper instruction (:fixed, :offset or :mid)
Rule = Struct.new(:type, :x, :y, :a, :b)

rules = {}

# read the instructions from stdin
$stdin.readlines(chomp: true).each do |line|
  next if line.empty?

  case line
  when /^([A-Z]+) is at (-?\d+),(-?\d+)$/
    rules[$1] = Rule.new(:fixed, $2.to_i, $3.to_i)
  when /^([A-Z]+) is ([+-]?\d+),([+-]?\d+) from ([A-Z]+)$/
    rules[$1] = Rule.new(:offset, $2.to_i, $3.to_i, $4)
  when /^([A-Z]+) is between ([A-Z]+) and ([A-Z]+)$/
    rules[$1] = Rule.new(:mid, 0, 0, $2, $3)
  end
end

# now we solve recursively
def solve(name, rules, cache)
  return cache[name] if cache.key?(name)

  rule = rules[name]

  pos = case rule.type
        when :fixed
          Pos.new(rule.x, rule.y)
        when :offset
          base = solve(rule.a, rules, cache)
          Pos.new(base.x + rule.x, base.y + rule.y)
        when :mid
          p1 = solve(rule.a, rules, cache)
          p2 = solve(rule.b, rules, cache)
          Pos.new((p1.x + p2.x) / 2, (p1.y + p2.y) / 2)
        end

  cache[name] = pos
end

shovel = solve('SHOVEL', rules, {})
puts "#{shovel.x},#{shovel.y}"
