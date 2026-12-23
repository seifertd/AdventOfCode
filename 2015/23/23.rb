class Solution
  def run(reg)
    program = input.to_a
    counter = 0
    while counter < program.size
      line = program[counter]
      cmd, arg1, arg2 = line.split(/,? /)
      case cmd
      when 'inc'
        reg[arg1] += 1
      when 'tpl'
        reg[arg1] *= 3
      when 'hlf'
        reg[arg1] /= 2
      when 'jmp'
        offset = arg1.to_i
        counter += (offset - 1)
      when 'jie'
        val = reg[arg1]
        offset = arg2.to_i
        if val.even?
          counter += (offset - 1)
        end
      when 'jio'
        val = reg[arg1]
        offset = arg2.to_i
        if val == 1
          counter += (offset - 1)
        end
      end
      debug { "CMD: #{cmd} ARG1: #{arg1} ARG2: #{arg2} COUNTER: #{counter} REG: #{reg.inspect}\n" }
      counter += 1
    end
    debug { "REGISTERS: #{reg.inspect}\n" }
  end
  def part1
    reg = {'a' => 0, 'b' => 0}
    run(reg)
    reg['b']
  end
  def part2
    reg = {'a' => 1, 'b' => 0}
    run(reg)
    reg['b']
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
