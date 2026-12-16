class Range
  def intersect(other)
    return nil unless self.overlap?(other)
    [other.begin, self.begin].max..[other.end,self.end].min
  end
end

class Solution
  def part1
    acc = 2026
    eval input.to_a.join("\n")
    acc
  end
  def apply_transform(value, transform)
    if transform.start_with?("acc")
      delta = transform.split(" + ").last.to_i
      value - delta
    else
      delta = transform.to_i
      delta - value
    end
  end
  def part2
    code = input.to_a
    values = Set.new [(2026..2026)]
    debug { "START: #{values.inspect}\n" }
    code.reverse.each.with_index do |rule, rule_idx|
      transform, condition = rule.split(" if ")
      _, transform = transform.split(" = ")
      true_range = nil
      false_range = nil
      if condition
        _, ltgt, val = condition.split(/ ([<>]) /)
        val = val.to_i
        if ltgt == '>'
          true_range = ((val+1)..Float::INFINITY)
          false_range = (-Float::INFINITY..val)
        else
          true_range = (-Float::INFINITY..(val-1))
          false_range = (val..Float::INFINITY)
        end
      end
      debug { "TRANSFORM: #{transform.inspect} CONDITION: #{condition.inspect} CONDRANGE: #{true_range.inspect}\n" }
      if true_range
        values = values.each_with_object(Set.new) do |r, nvs|
          # Transformed case
          transformed = Range.new(*[apply_transform(r.first, transform), apply_transform(r.last, transform)].sort)
          new_range = transformed.intersect(true_range)
          #debug { "   - CONDITIONAL TEST WITH TRANSFORMED: #{transformed.inspect} | #{true_range.inspect} => #{new_range.inspect}\n" }
          nvs << new_range if new_range
          # untransformed case
          new_range = r.intersect(false_range)
          #debug { "   - CONDITIONAL TEST WITH UNTRANSFORMED: #{r.inspect} | #{false_range.inspect} => #{new_range.inspect}\n" }
          nvs << new_range if new_range
        end
      else
        values = values.each_with_object(Set.new) do |r, nvs|
          if r.first == r.last
            v = apply_transform(r.first, transform)
            nvs << Range.new(v, v)
          else 
            nvs << Range.new(*[apply_transform(r.first, transform), apply_transform(r.last, transform)].sort)
          end
        end
      end
      # TODO: MERGE RANGES
      current = nil
      values = values.sort_by {|r| r.begin }.each_with_object(Set.new) do |r, nvs|
        if current.nil?
          current = r
          next
        end
        if r.begin - current.end <= 1
          current = (current.begin..[r.end, current.end].max)
          nvs << current
        else
          nvs << current
          current = r
        end
      end
      values << current if !current.nil?
      debug { "NEW VALUES: #{values.inspect}\n" }
    end
    values.map(&:size).sum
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
