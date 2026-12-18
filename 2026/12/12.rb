require_relative '../../common/point'
require_relative '../../common/astar'
class Solution
  UP = 0
  DOWN = 1
  RIGHT = 2
  LEFT = 3
  Room = Struct.new(:name, :rcells, :mcells, :rows, :cols, :path_costs) do
    def initialize(n)
      self.name = n
      self.rcells = ''
      self.mcells = ''
      self.path_costs = {}
    end
    def init_path_costs
      # Doors at the middle of each wall, indexed UP, DOWN, RIGHT, LEFT.
      # Points are (x = column, y = row).
      points = [
        Point.new(self.cols / 2, 0),
        Point.new(self.cols / 2, self.rows - 1),
        Point.new(self.cols - 1, self.rows / 2),
        Point.new(0, self.rows / 2)
      ]
      (0..3).each do |s_idx|
        (0..3).each do |g_idx|
          # Only search pairs with goal < source
          next if g_idx >= s_idx
          start = points[s_idx]
          goal = points[g_idx]
          path = AStar.optimal_path(self, start, goal)
          if !path.empty?
            self.path_costs["#{s_idx}-#{g_idx}"] = path.length - 1
            self.path_costs["#{g_idx}-#{s_idx}"] = path.length - 1
          end
        end
      end
    end
    def g_score(f, t)
      1
    end
    def h_score(f, t, g)
      t.taxi_dist(g)
    end
    def print_grid(type)
      cells = type == :r ? self.rcells : self.mcells
      cells.split(//).each_slice(self.cols).map(&:join).join("\n")
    end
    def neighbors(node)
      [
        Point.new(node.x + 1, node.y),
        Point.new(node.x - 1, node.y),
        Point.new(node.x, node.y + 1),
        Point.new(node.x, node.y - 1)
      ].reject do |p|
        c = p.y * self.cols + p.x
        p.x < 0 || p.y < 0 || p.x > self.cols - 1 || p.y > self.rows - 1 || self.mcells[c] == '#'
      end
    end
  end
  # Struct for A* for recursive grid
  # Points are (x = column, y = row, z = side the square was entered by).
  # The four "virtual" nodes sit just outside the middle of each side, with
  # z = nil. A search starts at one and ends at another (the goal), so a
  # path's cost is the sum of g_score along it, minus 1 for the step onto
  # the goal (see path_cost).
  RGrid = Struct.new(:cells, :rows, :cols, :prev_costs, :goal) do
    def g_score(f, t)
      # Leaving the virtual start crosses no square, so it is free
      return 0 if off_grid?(f)
      c = cost(f, t)
      raise "Invalid path from NODE #{f} to #{t}" if c.nil?
      c + 1
    end
    def h_score(f, t, g)
      Point.new(t.x, t.y).taxi_dist(Point.new(g.x, g.y))
    end
    def neighbors(n)
      if off_grid?(n)
        # Virtual start: the only move is into the square it touches,
        # entering by the side it sits on
        entry = if n.y < 0 then UP
                elsif n.y >= self.rows then DOWN
                elsif n.x < 0 then LEFT
                else RIGHT
                end
        return [ Point.new(n.x.clamp(0, self.cols - 1), n.y.clamp(0, self.rows - 1), entry) ]
      end
      [
        Point.new(n.x - 1, n.y),
        Point.new(n.x + 1, n.y),
        Point.new(n.x, n.y - 1),
        Point.new(n.x, n.y + 1)
      ].select do |p|
        # Only moves the letter in this square allows from the side we entered by
        next false if cost(n, p).nil?
        # Off the grid, only the goal can be stepped onto
        next p == self.goal if off_grid?(p)
        # The side we enter the next square by
        p.z = dir_f_to_t(p, n)
        true
      end
    end
    def path_cost(path)
      path.each_cons(2).sum { |f, t| g_score(f, t) } - 1
    end
    def off_grid?(p)
      p.x < 0 || p.y < 0 || p.x >= self.cols || p.y >= self.rows
    end
    # Price of crossing f's square from the side it was entered by to the
    # side facing t, or nil if that letter can't make that move
    def cost(f, t)
      cost_key = [f.z, dir_f_to_t(f,t)].sort.map(&:to_s).join('-')
      cell_coord = f.y * self.cols + f.x
      costs = prev_costs.fetch(self.cells[cell_coord])
      costs[cost_key]
    end
    def dir_f_to_t(f, t) 
      fdt = f.direction_to(t)
      case fdt
      when :n
        UP
      when :s
        DOWN
        when :e
        RIGHT
      when :w
        LEFT
      else
        raise "Illegal direction from #{f} to #{t}: #{fdt}"
      end
    end
  end
  def parse
    @rooms = {} 
    room_name = nil
    room = nil
    input do |line|
      next if line.empty?
      if line.match(/Room "(.)":/)
        if !room.nil?
          room.rows = room.rcells.size / room.cols
          room.init_path_costs
          @rooms[room_name] = room
        end
        room_name = $1
        room = Room.new(room_name)
        next
      end
      if line.match(/[#.]+/)
        room.mcells << line
      else
        room.cols ||= line.size
        room.rcells << line
      end
    end
    # get the last one
    room.rows = room.rcells.size / room.cols
    room.init_path_costs
    @rooms[room_name] = room
  end
  def part1
    parse
    debug { "Loaded #{@rooms.size} rooms\n" }
    room_T = @rooms['T']
    mid = room_T.rows / 2
    n = room_T.cols
    virt_pts = [
      Point.new(mid, -1),                  # UP
      Point.new(mid, room_T.rows),         # DOWN
      Point.new(room_T.cols, mid),         # RIGHT
      Point.new(-1, mid)                   # LEFT
    ]
    prev_costs = @rooms.transform_values(&:path_costs)
    9.times do |round|
      next_costs = {}
      @rooms.each do |name, room|
        next_costs[name] = {}
        (0..3).each do |s_idx|
          (0..3).each do |g_idx|
            next if g_idx >= s_idx
            grid = RGrid.new(room.rcells, room.rows, room.cols,
                             prev_costs, virt_pts[g_idx])
            path = AStar.optimal_path(grid, virt_pts[s_idx], virt_pts[g_idx])
            next if path.empty?
            cost = grid.path_cost(path)
            next_costs[name]["#{s_idx}-#{g_idx}"] = cost
            next_costs[name]["#{g_idx}-#{s_idx}"] = cost
          end
        end
      end
      prev_costs = next_costs
      debug { "After round #{round+1}, dist: #{prev_costs['T']["#{LEFT}-#{RIGHT}"]}\n" }
    end
    prev_costs['T']["#{LEFT}-#{RIGHT}"]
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
