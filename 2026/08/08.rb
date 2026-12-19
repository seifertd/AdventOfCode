class Solution
  def parse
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
    return [seed, start, length]
  end
  def part1
    seed, start, length = parse
    n = 0
    loop do
      source = seed[n, n+1]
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
    seed, start, length = parse
    ans = ''
    # Based on notes.txt
    length.times do |pw_idx|
      curr_idx = start + 100000000000000 - 1 + pw_idx
      while curr_idx >= seed.length
        chunk = (Integer.sqrt(1 + 8 * ( curr_idx - seed.length ) ) - 1 ) / 2
        offset = curr_idx - (seed.length + chunk * (chunk + 1) / 2)
        curr_idx = 2 * chunk - offset
      end
      ans << seed[curr_idx]
    end
    ans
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
