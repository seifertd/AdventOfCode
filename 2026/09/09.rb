class Solution
  RIGHT = 1
  DOWN = 2
  LEFT = 4
  UP = 8
  CHAR_TO_DIR = Hash.new(0).merge!({ 'F' => (DOWN | RIGHT),
              'L' => (UP | RIGHT),
              '|' => (UP | DOWN),
              '-' => (LEFT | RIGHT),
              'J' => (UP | LEFT),
              '7' => ( DOWN | LEFT)
  })
  TRACES = CHAR_TO_DIR.keys.join.sub('-','\-')
  DIR_TO_CHAR = CHAR_TO_DIR.invert
  Grid = Struct.new(:cells, :deduced_count, :rows, :cols, :segments, :loops)
  def parse
    grid = Grid.new
    grid.deduced_count = 0
    cells = input.to_a.map do |line|
      grid.deduced_count += line.count(TRACES)
      line.split(//)
    end
    grid.rows = cells.size
    grid.cols = cells[0].size
    grid.cells = cells.flatten
    grid
  end
  def print_grid(grid)
    debug { "ROWS: #{grid.rows} COLS: #{grid.cols} DEDUCED COUNT: #{grid.deduced_count}\n" }
    debug do
      grid.cells.each_with_index do |cell, idx|
        case cell
        when 'F'
          print '┌'
        when '7'
          print '┐'
        when 'L'
          print '└'
        when 'J'
          print '┘'
        when '-'
          print '─'
        when '|'
          print '│'
        else
          print cell
        end
        if idx % grid.cols == (grid.cols - 1)
          puts
        end
      end
      ''
    end
  end
  PRINT_TIMES = { '|' => 2, '-' => 3, 'F' => 5, '7' => 7, 'L' => 11, 'J' => 13 }
  def grid_print_time(grid)
    grid.cells.map.with_index do |cell, idx|
      r = idx / grid.cols
      c = idx % grid.cols
      t = (1 + r + c * 1000) * (PRINT_TIMES[cell] || 0)
      t
    end.sum
  end
  def cell_possible_conns(grid, idx)
    r = idx / grid.cols
    c = idx % grid.cols
    possible_conns = 0
    locked_conns = 0
    if r > 0
      nu = grid.cells[idx - grid.cols]
      locked_conns |= UP if (CHAR_TO_DIR[nu] & DOWN) > 0
      possible_conns |= UP if nu == '.' || (CHAR_TO_DIR[nu] & DOWN) > 0
    end
    if c > 0
      nl = grid.cells[idx - 1]
      locked_conns |= LEFT if (CHAR_TO_DIR[nl] & RIGHT) > 0
      possible_conns |= LEFT if nl == '.' || (CHAR_TO_DIR[nl] & RIGHT) > 0
    end
    if r < (grid.rows - 1)
      nd = grid.cells[idx + grid.cols]
      locked_conns |= DOWN if (CHAR_TO_DIR[nd] & UP) > 0
      possible_conns |= DOWN if nd == '.' || (CHAR_TO_DIR[nd] & UP) > 0
    end
    if c < (grid.cols - 1)
      nr = grid.cells[idx + 1]
      locked_conns |= RIGHT if (CHAR_TO_DIR[nr] & LEFT) > 0
      possible_conns |= RIGHT if nr == '.' || (CHAR_TO_DIR[nr] & LEFT) > 0
    end
    if locked_conns.to_s(2).count('1') == 2
      [locked_conns, locked_conns]
    else
      [possible_conns, locked_conns]
    end
  end
  def deduce_traces(grid)
    loop do
      old_count = grid.deduced_count
      grid.cells.each.with_index do |cell, idx|
        if cell == '.'
          pc, _ = cell_possible_conns(grid, idx)
          char = DIR_TO_CHAR[pc]
          if char
            grid.cells[idx] = char
            grid.deduced_count += 1
            #debug { "DEDUCED CHAR #{char} AT IDX: #{idx}\n" }
          end
        end
      end
      #debug { "DEDUCED COUNT: #{grid.deduced_count} old count: #{old_count}\n" }
      # print_grid
      break if grid.deduced_count == old_count
    end
  end
  def part1
    grid = parse
    deduce_traces(grid)
    print_grid(grid)
    grid_print_time(grid)
  end
  def neighbors_of(grid, idx, visited)
    neighbors = []
    r = idx / grid.cols
    c = idx % grid.cols
    if (conns & RIGHT) > 0 && c < (grid.cols - 1)
      neighbors << (idx + 1) unless visited[idx+1] 
    end
    if (conns & LEFT) > 0 && c > 0
      neighbors << (idx - 1) unless visited[idx-1] 
    end
    if (conns & UP) > 0 && r > 0
      neighbors << (idx - grid.cols) unless visited[idx-grid.cols] 
    end
    if (conns & DOWN) > 0 && r > (grid.rows - 1)
      neighbors << (idx + grid.cols) unless visited[idx+grid.cols] 
    end
    neighbors
  end
  def opposite(dir)
    case dir
    when UP
      DOWN
    when DOWN
      UP
    when LEFT
      RIGHT
    when RIGHT
      LEFT
    end
  end
  def follow(grid, start, idx, dir, visited)
    cols = grid.cols
    rows = grid.rows
    cells = grid.cells

    loop do
      if idx == start
        # loop detected, map idx to start
        return idx
      elsif start == -1
        start = idx
      end
      visited << idx

      r = idx / cols
      c = idx % cols
      n_idx = if dir == DOWN && r < (rows - 1)
                idx + cols
              elsif dir == UP && r > 0
                idx - cols
              elsif dir == LEFT && c > 0
                idx - 1
              elsif dir == RIGHT && c < (cols - 1)
                idx + 1
              end

      char = cells[n_idx]
      return idx if char == '.'

      opp = opposite(dir)
      n_dir = [UP, DOWN, LEFT, RIGHT].find do |ndir|
        ndir != opp && (CHAR_TO_DIR[char] & ndir) > 0
      end
      raise "Could not find next dir for #{n_idx}" if n_dir.nil?

      idx = n_idx
      dir = n_dir
    end
  end
  def map_segments(grid)
    visited = Set.new
    grid.segments = {}
    grid.loops = []
    grid.cells.each_with_index do |char, idx|
      prev_visited = visited.size
      if char != '.' && char != '#' && !visited.include?(idx)
        # we are in a segment, find the ends
        dirs = [UP, DOWN, LEFT, RIGHT].find_all { |ndir| (CHAR_TO_DIR[char] & ndir) > 0 }
        e1 = follow(grid, -1, idx, dirs.first, visited)
        e2 = follow(grid, -1, idx, dirs.last, visited)
        grid.segments[e1] = e2
        grid.segments[e2] = e1
        if e1 == e2
          loop_size = visited.size - prev_visited
          grid.loops << loop_size if loop_size > 1
        end
      end
    end
  end
  def find_path(initial_grid)
    target_path_size = initial_grid.cells.size - initial_grid.cells.count('#')

    stack = [initial_grid]
    while grid = stack.pop
      current = grid.cells.index('.')
      # Are we done?
      if current.nil?
        if grid.segments.size == 1
          return grid
        end
        #print_grid(grid)
        next
      end
      pc, lc = cell_possible_conns(grid, current)
      #puts "IDX: #{current} locked: #{lc} possible: #{pc} => #{pc & ~lc}\n"
      pc = pc & ~lc
      [UP, DOWN, LEFT, RIGHT].reverse_each do |dir|
        next unless (pc & dir) > 0
        #puts "FIND PATH: AT INDEX #{current}, trying #{dir},#{lc}: #{DIR_TO_CHAR[dir | lc].inspect} STACK: #{stack.size}"
        newgrid = Grid.new
        newgrid.cols = grid.cols
        newgrid.rows = grid.rows
        newgrid.deduced_count = grid.deduced_count
        newgrid.cells = grid.cells.dup
        newgrid.cells[current] = DIR_TO_CHAR[dir | lc]
        deduce_traces(newgrid)
        map_segments(newgrid)
        next if newgrid.loops.any? {|loop_sz| loop_sz > 1 && loop_sz < (newgrid.cells.size - newgrid.cells.count('#')) }
        stack << newgrid
      end
    end
    nil
  end
  def part2
    grid = parse
    deduce_traces(grid)
    map_segments(grid)
    print_grid(grid)
    start = grid.cells.index('.')
    debug { "START INDEX: #{start}\n" }
    pc, lc = cell_possible_conns(grid, start)
    debug { "START CONNS: LOCKED: #{lc} POSSIBLE: #{pc}\n" }
    debug { "SEGMENTS: #{grid.segments.length}\n" }
    debug { "FREE NODES: #{grid.cells.count{|c| c == '.'}}\n" }
    filled_grid = find_path(grid)
    print_grid(filled_grid)
    grid_print_time(filled_grid)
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
