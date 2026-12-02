class Solution
  def get_counts
    nums = Hash.new{|h,k| h[k] = 0 }
    input do |line|
      nums[line.to_i] += 1
    end
    nums
  end
  def part1
    get_counts.
      sort_by { |k,v| -v }.
      take(3).
      map(&:first).
      inject(:*)
  end
  def part2
    get_counts.
      sort_by { |k,v| v }.
      take(3).
      map(&:first).
      inject(:*)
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
