require_relative '../../common/point'
require_relative '../../common/rref'

class Solution
  Node = Struct.new(:name, :location, :deps, :between) do
    def loc(nodes, visited = Set.new)
      #Solution.debug { "Getting location of node #{self.inspect}\n" }
      if self.location
        return self.location
      elsif self.between && self.between.size == 2
        bnodes = self.between.map {|n| nodes[n]}
        raise "COULD NOT FIND A BETWEEN DEP OF #{self.name}" if bnodes.any? {|n| n.name.nil?}
        retried = false
        locs = nil
        begin
          locs = bnodes.map do |bnode|
            visited << bnode.name
            loc = bnode.loc(nodes, visited)
          ensure
            visited.delete(bnode.name)
          end
        rescue StandardError => e
          if !retried
            bnodes = bnodes.reverse
            retried = true
            retry
          else
            raise e
          end
        end
        self.location = Point.new((locs.first.x + locs.last.x) / 2,
                                  (locs.first.y + locs.last.y) / 2)
      elsif self.deps
        # Find a dep with a known location and use it
        known, kdel = self.deps.to_a.find do |n, d|
          nodes[n].location
        end

        if known
          self.location = nodes[known].location.add(kdel)
        else
          unvisited_deps = self.deps.to_a.find_all do |n, d|
            !visited.include?(n)
          end
          raise "COULD NOT FIND A DEPENDENCY FOR #{self.inspect} THAT HAS NOT BEEN VISITED: #{visited.inspect}" if unvisited_deps.size == 0
          unvisited_deps.each do |name, delta|
            begin
              other = nodes[name]
              visited << name
              self.location = other.loc(nodes, visited).add(delta)
            ensure
              visited.delete(name)
            end
          rescue StandardError => e
          end
          if !self.location
            raise "COULD NOT FIND AN UNVISITED DEPENDENCY FOR #{self.inspect} THAT CAN RESOLVE A LOCATION"
          end
        end
      else
        raise "BAD NODE: #{self.inspect}"
      end
      self.location
    end
    def all_deps
      deps = []
      if self.deps
        deps.concat(self.deps.keys)
      end
      if self.between
        deps.concat(self.between)
      end
      deps
    end
  end
  def parse
    @nodes = Hash.new { |h,k| h[k] = Node.new }
    input do |line|
      match = line.match(/([A-Z]+) is (at (\d+,\d+)|([-+]\d+,[-+]\d+) from ([A-Z]+)|between ([A-Z]+ and [A-Z]+))/)
      if match
        if $3
          loc = Point.new(*$3.split(',').map(&:to_i))
          node = @nodes[$1]
          node.name = $1
          node.location = loc
        elsif $4 && $5
          delta = Point.new(*$4.split(',').map(&:to_i))
          node = @nodes[$1]
          node.name = $1
          node.deps ||= {}
          node.deps[$5] = delta
          # Reverse 
          other = @nodes[$5]
          other.name = $5
          other.deps ||= {}
          other.deps[$1] = delta.neg
        elsif $6
          node = @nodes[$1]
          node.name = $1
          node.between = $6.split(" and ")
        else 
          raise "COULD NOT PARSE: #{line}"
        end
      else
        raise "COULD NOT PARSE: #{line}"
      end
    end
  end
  def part1
    parse
    Solution.debug { "SHOVEL: #{@nodes['SHOVEL'].inspect}\n" }
    shovel = @nodes['SHOVEL'].loc(@nodes)
    "#{shovel.x},#{shovel.y}"
  end
  Equation = Struct.new(:vars, :coefficients, :constant)
  def part2
    equations = []
    input do |line|
      if line.match(/^([A-Z]+) is at (\d+),(\d+)$/)
        equations << Equation.new([$1], 1, Point.new($2.to_i, $3.to_i))
      elsif line.match(/^([A-Z]+) is ([+-]\d+),([+-]\d+) from ([A-Z]+)$/)
        equations << Equation.new([$1,$4], [1, -1], Point.new($2.to_i, $3.to_i))
      elsif line.match(/^([A-Z]+) is between ([A-Z]+) and ([A-Z]+)$/)
        equations << Equation.new([$1, $2, $3], [2, -1, -1], Point.new(0, 0))
      else
        raise "Could not parse: #{line}"
      end
    end
    equation_index = Hash.new { |h,k| h[k] = [] }
    equations.each.with_index do |eq, eq_idx|
      eq.vars.each do |v|
        equation_index[v] << eq_idx
      end
    end
    system = Set.new
    var_to_solve = ENV['VARIABLE'] || 'X'
    queue = [var_to_solve]
    vars_in_system = {}
    while queue.size > 0
      var = queue.pop
      vars_in_system[var] ||= vars_in_system.size
      equation_index[var].each do |eq_idx|
        eq = equations[eq_idx]
        system << eq
        eq.vars.each do |nvar|
          queue << nvar if !vars_in_system.has_key?(nvar)
        end
      end
    end
    raise "Could not determine system for #{var_to_solve}" if system.size == 0
    Solution.debug { "System of equations of size: #{system.size}\n" }
    Solution.debug { "Uniq variables: #{vars_in_system.inspect}\n" }
    system = system.map do |eq|
      new_row = Array.new(vars_in_system.size + 1, 0)
      eq.vars.each_with_index do |v, idx|
        s_idx = vars_in_system[v]
        new_row[s_idx] = eq.coefficients[idx]
        new_row[-1] = eq.constant
      end
      new_row
    end
    system_for_x = system.map do |row|
      row = row.dup
      row[-1] = row[-1].x
      row
    end
    solution_for_x = RREF.solve(system_for_x)
    system_for_y = system.map do |row|
      row = row.dup
      row[-1] = row[-1].y
      row
    end
    solution_for_y = RREF.solve(system_for_y)
    "#{solution_for_x[0][-1].to_i},#{solution_for_y[0][-1].to_i}"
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
  def debug(&)
    Solution.debug(&)
  end
  def self.debug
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
