class Solution
  def solve(target, limit)
    houses = [1] * target
    2.upto(target - 1) do |i|
      0.upto([target / i, limit].min - 1) do |j|
        ind = i*j
        if houses.size <= ind
          raise "INDEX TO HIGH: #{ind} i=#{i} j=#{j}, ARRAY SIZE: #{houses.size}"
        end
        houses[ind] += i
      end
      if houses[i] >= target
        return i
      end
    end
  end
  def part1
    target = input.first.to_i
    debug { "TARGET: #{target}\n" }
    solve(target / 10, target / 10)
  end

  def part2
    target = input.first.to_i
    debug { "TARGET: #{target}\n" }
    solve(target / 11, 50)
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
