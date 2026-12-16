require_relative '../../common/point'
require_relative '../../common/astar'
class Solution
  Subgrids = Struct.new(:grids, :distances) do
    def initialize(grids)
      self.grids = grids
      Solution.debug { "Creating Subgrids for #{self.grids.size} grids\n" }
      self.distances = grids.map do |g|
        bot, shelter = g.bot_to_shelter.first
        Solution.debug { "Grid rows: #{g.rows} cols: #{g.cols} start: #{bot} goal: #{shelter}\n" }
        d = g.bfs_distances(shelter)
        Solution.debug { "   -> CALCULATED: #{d.size} DISTANCES\n" }
        d
      end
    end
    def g_score(p1, p2)
      1
    end
    def h_score(from_tuple, to_tuple, goal_tuple)
      self.grids.each.with_index.map do |g, idx|
        score = self.distances[idx][to_tuple[idx]] || Float::INFINITY
        score
      end.max
    end
    def neighbors(tuple, path)
      n = []
      p_invalid = proc do |p, g_idx| 
        g = self.grids[g_idx]
        cell_coord = p.x * g.cols + p.y
        p.x < 0 || p.x > g.rows - 1 ||
          p.y < 0 || p.y > g.cols - 1 ||
          g.cells[cell_coord] == '#'
      end
      [:up, :down, :left, :right].each do |dir|
        new_tup = tuple.each.with_index.map do |p, g_idx|
          np = case dir
          when :up
            Point.new(p.x - 1, p.y)
          when :down
            Point.new(p.x + 1, p.y)
          when :left
            Point.new(p.x, p.y - 1)
          when :right
            Point.new(p.x, p.y + 1)
          end
          #puts "TUPLE #{g_idx} from p #{p.inspect} to p: #{np.inspect}"
          p_invalid.(np, g_idx) ? p : np
        end
        n << new_tup unless new_tup == tuple
      end
      n
    end
  end
  Grid = Struct.new(:cells, :rows, :cols) do
    def g_score(p1, p2)
      1
    end
    def print
      self.cells.each_slice(self.cols) do |slice|
        puts slice.join
      end
      puts "Rows: #{self.rows} Cols: #{self.cols} Cells: #{self.cells.size}"
    end
    def h_score(f, t, goal)
      t.taxi_dist(goal)
    end
    def neighbors(p, path)
      n = [ Point.new(p.x - 1, p.y),
        Point.new(p.x + 1, p.y),
        Point.new(p.x, p.y - 1),
        Point.new(p.x, p.y + 1)
      ].filter do |p|
        !(p.x < 0 || p.x > self.rows - 1 || p.y < 0 || p.y > self.cols - 1 || self.cells[p.x * self.cols + p.y] == '#' || path.include?(p))
      end
      n
    end
    def v_lines
      (0..(self.cols-1)).find_all do |c|
        (0..(self.rows-1)).all? do |r|
          self.cells[r*self.cols + c] == '#'
        end
      end
    end
    def bfs_distances(goal)
      q = [goal]
      distance = {goal => 0}
      until q.empty?
        p = q.shift
        self.neighbors(p, distance).each do |n|
          distance[n] = distance[p] + 1
          q << n
        end
      end
      distance
    end
    def subgrids
      self.v_lines.each_cons(2).map do |(ly, ry)|
        sg_cols = ry - ly + 1
        sg_rows = self.rows
        sg = Grid.new([], sg_rows, sg_cols)
        self.cells.each_slice(self.cols) do |row|
          sg.cells.concat(row.slice(ly, sg_cols))
        end
        sg
      end
    end
    def bots
      @bots ||= all('@')
    end
    def shelters
      @shelters ||= all('S')
    end
    def bot_to_shelter
      #puts "VLINES: #{self.v_lines.each_cons(2).to_a.inspect}"
      #puts "BOTS: #{self.bots.inspect}"
      #puts "SHELTERS: #{self.shelters.inspect}"
      self.bots.map do |bot|
        cl = self.v_lines.each_cons(2).find do |pair|
          bot.y > pair[0] && bot.y < pair[1]
        end
        s = self.shelters.find_all do |sh|
          ans = sh.y > cl[0] && sh.y < cl[1]
          #puts "CHECKING LINES: #{sh.y} > #{cl[0]} && #{sh.y} < #{cl[1]}: #{sh}: #{ans}"
          ans
        end
        if s.size != 1
          raise "Did not find the unique shelter between lines: #{cl.inspect} for Bot #{bot}: #{s.inspect}"
        end
        [bot, s[0]]
      end
    end
    def all(char)
      self.cells.each.with_index.inject([]) do |arr, (c, idx)|
        if c == char
          r = idx / self.cols
          c = idx % self.cols
          arr << Point.new(r, c)
        end
        arr
      end
    end
  end
  def parse
    @grids = []
    input do |line|
      if @grids.size == 0 || line.empty?
        @grids << Grid.new([])
      end
      next if line.empty?
      grid = @grids.last
      grid.cells.concat line.split(//)
      grid.cols ||= grid.cells.size
    end
    @grids.each do |g|
      g.rows = g.cells.size / g.cols
    end
  end
  def part1
    parse
    debug { "GRIDS: #{@grids.size}\n" }
    @grids.map do |grid|
      debug { "Grid: rows:#{grid.rows} cols: #{grid.cols} Bot-Shelters: #{grid.bot_to_shelter.inspect}\n" }
      grid.bot_to_shelter.map do |(bot, shelter)|
        path = AStar.optimal_path(grid, bot, shelter)
        debug { "BOT: #{bot} => #{shelter} PATH: #{path.size}\n" }
        path.size - 1
      end.sum
    end.inject(:*)
  end
  def part2
    parse
    @grids.map do |grid|
      sg = Subgrids.new(grid.subgrids)
      start = sg.grids.map do |sg|
        sg.bot_to_shelter[0].first
      end
      goal = sg.grids.map do |sg|
        sg.bot_to_shelter[0].last
      end
      path = AStar.optimal_path(sg, start, goal)
      debug { "START: #{start.inspect} GOAL: #{goal.inspect} PATH: #{path.size - 1}\n" }
      path.size - 1
    end.inject(:*)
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
