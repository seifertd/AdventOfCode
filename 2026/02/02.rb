class Solution
  def part1
    pattern = "roygbv".split(//)
    program = input.to_a.join
    debug { "Pattern: #{pattern.inspect}\n" }
    debug { "Program: #{program.inspect}\n" }
    distance = 0
    program.each_char do |c|
      idx = pattern.index(c)
      dist = idx.zero? ? 6 : idx
      debug { "Char: #{c} idx: #{idx} n_dist: #{dist}\n" }
      distance += dist
      pattern.rotate!(idx)
    end
    distance
  end

  def dist_of_char(c, pattern)
    idx = pattern.index(c)
    idx.zero? ? 6 : idx
  end
  def part2
    pattern = "roygbv".split(//)
    program = input.to_a.join.split(//)
    debug { "Pattern: #{pattern.inspect}\n" }
    debug { "Program: #{program.inspect}\n" }
    distance = 0
    new_program = []
    while program.length > 0
      uniq_wps = program.uniq.map{|c| [c, dist_of_char(c, pattern)]}.sort_by(&:last).reverse
      debug { "UNIQ WPS: #{uniq_wps.inspect}\n" }
      uniq_wps.each do |c, dist|
        debug { "C: #{c} DIST: #{dist}\n" }
        if c_idx = program.index(c)
          distance += dist
          idx = dist == 6 ? 0 : dist
          pattern.rotate!(idx)
          new_program << program.delete_at(c_idx)
          debug { "Char: #{c} idx: #{idx} dist: #{dist} c_idx: #{c_idx}\n" }
          break
        end
      end
    end
    debug { "NEW PROGRAM: #{new_program.join}\n" }
    distance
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
