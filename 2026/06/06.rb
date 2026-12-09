require_relative '../../common/point'

class Solution
  def parse
    @graph = Hash.new { |h,k| h[k] = Set.new }
    input do |line|
      from, to = line.split('-')
      to = to.split(',')
      @graph[from].merge(to)
      to.each do |a|
        @graph[a] << from
      end
    end
    @nodes = @graph.keys.uniq
    @grid_size = Math.sqrt(@nodes.size).to_i
    debug { "Read graph, number of nodes = #{@nodes.size} Grid Size: #{@grid_size}\n" }
  end

  def print_grid(grid, show_only = ['1','2','3','2026'])
    debug {
      grid.map do |row|
        row.map do |node|
          if show_only.include?(node)
            node == '2026' ? '#' : node
          else
            '.'
          end
        end.join(" ")
      end.join("\n") + "\n"
    }
  end

  def part1
    parse
    fill_grid
    @grid[@grid_size / 2 ][@grid_size / 2]  
  end

  def part2
    parse
    fill_grid
    print_grid(@grid)
    translate = [
      [ @coords['1'], Point.new(47,30) ],
      [ @coords['2'], Point.new(29,59) ],
      [ @coords['3'], Point.new(56,35) ]
    ]
    transforms = [
      ->(p) { Point.new(p.x, p.y) },     # identity
      ->(p) { Point.new(p.y, -p.x) },    # rotate 90
      ->(p) { Point.new(-p.x, -p.y) },   # rotate 180
      ->(p) { Point.new(-p.y, p.x) },    # rotate 270
      ->(p) { Point.new(-p.x, p.y) },    # mirror rows
      ->(p) { Point.new(p.x, -p.y) },    # mirror cols
      ->(p) { Point.new(p.y, p.x) },     # transpose
      ->(p) { Point.new(-p.y, -p.x) }    # anti transpose
    ]
    s, t = translate.first
    transform = transforms.filter_map do |f|
      r = f.(s)
      d = t.sub(r)
      ok = translate.all? do |p, q|
        a = f.(p)
        a.add(d).eql?(q)
      end
      ok ? [f, d] : nil
    end

    if transform.size != 1
      raise "Ambiguous input, they are all on a straight line"
    elsif transform.size == 0
      raise "Input is not consistent"
    end
    f, d = transform.first
    f.(@coords['2026']).add(d)
  end

  def part2_old
    parse
    fill_grid
    print_grid(@grid)
    desired = { '1' => Point.new(47,30),
                '2' => Point.new(29,59),
                '3' => Point.new(56,35) }
    diff = nil
    ans = ""
    ['1','2','3','2026'].each do |n|
      str = "#{n}: #{@coords[n]} => #{desired[n]}"
      if n != '2026'
        ndiff = desired[n].sub(@coords[n])
        if diff && !diff.eql?(ndiff)
          raise "Inconsistent diff: #{ndiff} old diff: #{diff}"
        end
        diff = ndiff
        str << " diff: #{diff}"
      else
        raise "No diff" if diff.nil?
        ans = @coords[n].add(diff)
        str << ans.to_s
      end
      str << "\n"
      debug { str }
    end
    "#{ans.x},#{ans.y}"
  end

  def fill_grid
    @grid = Array.new(@grid_size) { Array.new(@grid_size) { '.' } }
    # Find the four corners, they will have exactly 2 connections each
    corners = @graph.find_all do |(n, connections)|
      connections.size == 2
    end
    # pick one as top left
    @grid[0][0] = corners.first.first
    @coords = {}
    @coords[corners.first.first] = Point.new(0,0)

    # Fill in the rest of the grid left to right, top to bottom
    # Cases:
    # 1. edge: exactly 3 connections
    1.upto(@grid_size * @grid_size - 1) do |a|
      c = a % @grid_size
      r = a / @grid_size
      # look up if in first column, otherwise look left
      p = c > 0 ? @grid[r][c-1] : @grid[r-1][c]

      raise "Could not find previous node at r=#{r},c=#{c}\n" if p.nil?
      # Look for the child of p with either 3 or 4 children:
      # 3 if we are on top or bottom edge, 4 otherwise
      nc = if r == 0 || r == (@grid_size - 1)
             if c == 0 || c == (@grid_size - 1)
               2
             else
               3
             end
           else
             if c == 0 || c == (@grid_size - 1)
               3
             else
               4
             end
           end
      n = @graph[p].find_all do |c|
        @graph[c].size == nc && !@coords[c]
      end
      raise "Could not find next node at r=#{r},c=#{c}, previous node = #{p}, num children = #{nc}" if n.empty?
      if r == 0 || n.size == 1
        # Pick an arbitrary/the sole one
        n = n[0]
      else
        # Pick out the one that fits with row above
        t = @grid[r-1][c]
        n = n.find_all { |c| @graph[c].include?(t) }
        raise "Found multiple next node at r=#{r},c=#{c}, previous node = #{p}, num children = #{nc}, nodes: #{n.inspect}" if n.size > 1
        n = n[0]
      end
      raise "NO NEXT NODE at r=#{r},c=#{c} p=#{p}" if n.nil?
      @grid[r][c] = n
      @coords[n] = Point.new(r,c)
    end
    debug { "Node 1: #{@coords['1']}\n" }
    debug { "Node 2: #{@coords['2']}\n" }
    debug { "Node 3: #{@coords['3']}\n" }
    debug { "Node 2026: #{@coords['2026']}\n" }
  rescue Exception => e
    puts "ERROR: #{e}"
    puts e.backtrace
    print_grid(@grid)
    raise e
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
