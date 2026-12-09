class Solution
  def calc(curr, op)
    case op
    when /^(\d)$/
      "#{curr}#{$1}".to_i
    when /^\*(\d)$/
      curr * $1.to_i
    when /^\/(\d)$/
      curr / $1.to_i
    when /^(\d)->(\d)$/
      curr.to_s.gsub($1, $2).to_i
    when 'oct'
      curr.to_s(8).to_i
    when 'bksp'
      curr.to_s.chop.to_i
    else
      raise "Unsupported op: <#{op}>"
    end
  end
  def shortest(target, results, presses, ops, max_length = 3)
    return nil if presses.first >= max_length
    #debug { "RESULTS: #{results.inspect}\n" }
    #debug { "PRESSES: #{presses.inspect}\n" }
    ops.each.with_index do |op, idx|
      results[idx] = calc(results[idx], op)
      #presses[idx] << op
      presses[idx] += 1
      #debug { "OP: #{op.inspect} IDX: #{idx.inspect} RES: #{results[idx]} PRESSES: #{presses[idx]}\n" }
      return presses[idx] if results[idx] == target
    end
    #debug { "RESULTS: #{results.inspect}\n" }
    #debug { "PRESSES: #{presses.inspect}\n" }
    results.each.with_index do |result, idx|
      ans = shortest(target, [result]*ops.size, [presses[idx]]*ops.size, ops, max_length)
      return ans if ans
    end
    nil
  end
  def all(num = 0, results = Set.new, ops)
    puts "RESULTS: #{results.size}"
    return if results.include?(num)
    results << num
    return if num > 9999
    ops.each do |op|
      next_val = calc(num, op)
      return if next_val > 9999
      if next_val == num
        results << next_val
        return
      end
      all(next_val, results, ops)
    end
    all(num+1, results, ops)
  end
  def part1
    ops = input.map(&:to_s).join.scan(/\[([^\]]+)\]/).map do |m|
      m.first
    end
    answers = [0]
    2000.times do |num|
      next if num == 0
      result = shortest(num, [0]*ops.size, [0]*ops.size, ops, 3)
      if result && result <= 3
        debug { "#{num}: #{result}\n" }
        answers << num
      end
    end
    answers.sum
  end
  def part2
    ops = input.map(&:to_s).join.scan(/\[([^\]]+)\]/).map do |m|
      m.first
    end
    results = Set.new
    all(0, results, ops)
    puts "RESULTS: #{results.sort}"
    results.to_a.sum
  end
  def input
    if block_given?
      ARGF.each_line do |line|
        line.chomp!
        yield(line)
      end
    else
      return to_enum(:input)
    end
  end
  def debug
    print(yield) if ENV['DEBUG']
  end
end

if __FILE__ == $0
  err = 0
  if ARGV.length == 0
    err = 1
    puts "ERROR: no arg provided"
  elsif ARGV[0] == 'part1'
    ARGV.shift
    solution = Solution.new
    puts "Part 1: #{solution.part1}"
  elsif ARGV[0] == 'part2'
    ARGV.shift
    solution = Solution.new
    puts "Part 2: #{solution.part2}"
  else
    puts "ERROR: Unknown arguments: #{ARGV.inspect}"
  end
  if err > 0
    puts "Usage: ruby #{__FILE__} [part1|part2]"
  end
end
