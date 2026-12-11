class Solution
  COLORS = ['r', 'o', 'y', 'g', 'b', 'v']
  def min_code(barcode)
    1.upto(barcode.length) do |len|
      COLORS.repeated_permutation(len).each do |p|
        if p_fits(barcode, p)
          debug { "Barcode #{barcode} fits pattern: #{p} len: #{len}\n" }
          return len
        end
      end
    end
    raise "Could not find a pattern less than or equal to #{barcode.length} chars to fit: #{barcode}"
  end
  def p_fits(barcode, p)
    return false if p.nil? || p.length == 0
    stamped_qs = Array.new(p.length)
    barcode.split(//).each_with_index.all? do |c, idx|
      p_idx = idx % p.length
      if p[p_idx] == '?' && c != '?'
        if stamped_qs[p_idx].nil? || stamped_qs[p_idx] == c
          stamped_qs[p_idx] = c
        else
          # This pattern can't fit, we require incompatible chars
          debug { "INCOMPATIBLE at idx:#{idx} p_idx:#{p_idx} stamped:#{stamped_qs[p_idx]} pchar:#{c}\n" }
          debug { "PATTERN: #{p}\n" }
          debug { "STAMPS: #{stamped_qs.map{|sq| sq ? sq : '?'}.join}\n" }
          return false
        end
      end
      #puts "Checking #{p[p_idx]} -> c:#{c} at idx:#{idx}, p_idx:#{p_idx}, stamped:#{stamped_qs[p_idx].inspect}"
      ans = c == '?' || p[p_idx] == '?' || c == p[p_idx]
      if !ans
        #puts "incompat"
      end
      ans
    end
  end
  def part1
    input.to_a.map do |line|
      min_code(line)
    end.sum
  end
  def part2
    barcode = input.to_a.join
    debug { "BARCODE: #{barcode}\n" }
    p = ''
    ans = nil
    idx = 0
    barcode.split(//).each do |c|
      p << c
      debug { "Trying Pattern: #{p}\n" }
      if p_fits(barcode, p)
        ans = p.length
        break
      end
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
