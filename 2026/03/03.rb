require_relative "../../common/point"
class Solution
  def parse_grid
    @grid = input.map do |line|
      line.split(//)
    end
    @rows = @grid.size
    @cols = @grid[0].size
  end
  def is_square?(r, c, s)
    r < @rows && c < @cols && @grid[r][c] == '#' && 
      r + s - 1 < @rows && @grid[r+s-1][c] == '#' &&
      c + s - 1 < @cols && @grid[r][c+s-1] == '#' &&
      @grid[r+s-1][c+s-1] == '#'
  rescue Exception => e
    puts "ERROR: r:#{r} c:#{c} @rows=#{@rows} @cols=#{@cols} size=#{s}"
    raise e
  end
  def count
    er = @rows - 2
    ec = @cols - 2
    count = 0
    area = @rows * @cols
    area.times do |a|
      r = a / @cols
      c = a % @cols 
      max_size = [@rows - r, @cols - c].max
      2.upto(max_size) do |size|
        if is_square?(r, c, size)
          debug { "Found Square: r=#{r} c=#{c} size=#{size}\n" }
          count += 1
        end
      end
      break if r == er && c == ec
    end
    count
  end
  def part1
    parse_grid
    debug { "Grid: rows=#{@rows} cols=#{@cols}\n" }
    count
  end
  def squares_at(x,y,s)
    return 0 if y + s >= @cols
    min_dx = [0, s-x].max
    max_dx = [s - 1, @rows - 1 - x].min
    return 0 if min_dx > max_dx
    squares = 0
    min_dx.upto(max_dx) do |dx|
      dy = s - dx
      sq = [
        Point.new(x,y),
        Point.new(x+dx, y+dy),
        Point.new(x+dx-dy, y+dy+dx),
        Point.new(x-dy,y+dx)
      ]
      squares += 1 if sq.all?{ |p| @grid[p.x][p.y] == '#' }
    end
    squares
  end
  def all_squares
    total = 0
    (@rows * @cols).times do |a|
      x, y = a.divmod(@cols)
      max_size = [@rows - 1, @cols - 1 - y].min
      1.upto(max_size) do |size|
        total += squares_at(x,y,size)
      end
    end
    total
  end
  def part2
    parse_grid
    all_squares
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
