class Solution
  def part1
    raise "part1 solution not implemented"
  end
  def part2
    raise "part2 solution not implemented"
  end
  def input(file = nil, &)
    return to_enum(:input, file) unless block_given?
    lines = file ? File.foreach(File.expand_path(file, __dir__), chomp: true) : ARGF.each_line(chomp: true)
    lines.each(&)
  end
  def self.debug
    print(yield) if ENV['DEBUG']
  end
  def debug(&)
    Solution.debug(&)
  end
end

if __FILE__ == $0
  part = ARGV.shift
  abort "Usage: ruby #{__FILE__} [part1|part2] [file...]" unless %w[part1 part2].include?(part)
  puts "Part #{part[-1]}: #{Solution.new.send(part)}"
end
