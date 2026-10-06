class Solution
  def neighbors(n)
    @edges.find_all do |e|
      e[0] == n || e[1] == n
    end.inject(Set.new) do |s, e|
      s << e[0] if e[0] != n
      s << e[1] if e[1] != n
      s
    end
  end
  def min_dist(n1, n2)
    @min_dist = 1_000_000
    visited = Set.new([n1])
    min_dist_dfs(n1, n2, visited, 0)
    @min_dist
  end
  def min_dist_dfs(n1, n2, visited, curr_dist)
    if n1 == n2
      @min_dist = [@min_dist, curr_dist].min
      return
    end
    if curr_dist >= @min_dist
      return
    end
    neighbors(n1).each do |neigh|
      if !visited.include?(neigh)
        visited << neigh
        min_dist_dfs(neigh, n2, visited, curr_dist + 1)
        visited.delete(neigh)
      end
    end
  end
  def parse
    @nodes = []
    @edges = []
    input do |line|
      n1, others = line.split(': ')
      @nodes << n1
      others.split(" ").each do |n2|
        @edges << [n1, n2]
      end
    end
    debug { "Nodes: #{@nodes.count}\n" }
    debug { "Edges: #{@edges.count}\n" }
    distances = []
    @nodes.each do |n1|
      @nodes.each do |n2|
        next if n1 == n2
        distances << [min_dist(n1,n2), n1, n2]
      end
    end
  end

  def part1
    parse
    42
  end
  def part2
    raise "part2 solution not implemented"
  end
  def input
    ARGF.each_line do |line|
      line.chomp!
      yield(line)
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
