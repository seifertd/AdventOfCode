class Solution
  def part1
    seed, start, length = nil
    input do |line|
      if seed.nil?
        seed = line.split(": ").last
      elsif start.nil?
        start = line.split(": ").last.to_i
      else
        length = line.split(": ").last.to_i
      end
    end
    debug { "SEED: #{seed} START: #{start} LEN: #{length}\n" }
    n = 0
    src_to_target = {}
    loop do
      source = seed[n, n+1]
      src_to_target[source] = source.reverse
      debug { "#{source[0,9].ljust(20)}(#{source[8]})(#{seed[-1]})#{source.reverse[0,8].rjust(20)}\n" }
      seed << source.reverse
      if seed.length >= start + length
        debug { "SEED:\n#{seed}\n" }
        seed = seed[start - 1, length]
        break
      end
      n += 1
    end
    seed
  end
  def part2
    raise "part2 solution not implemented"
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
