class Solution
  Item = Struct.new(:name, :cost, :damage, :armor)
  def parse
    @shop = Hash.new {|h,k| h[k] = [] }
    cat = nil
    input("shop.txt") do |line|
      if line.start_with?("Weapons")
        cat = @shop[:weapons]
        next
      elsif line.start_with?("Armor")
        cat = @shop[:armor]
        next
      elsif line.start_with?("Rings")
        cat = @shop[:rings]
        next
      end
      next if line.empty?

      match = line.scan(/(\w+(?: \+\d)?)\s+(\d+)\s+(\d+)\s+(\d+)/).first
      item, cost, damage, armor = match
      #debug { " -> item: #{item} cost: #{cost} damage: #{damage} armor: #{armor}\n" }
      cat << Item.new(item, cost.to_i, damage.to_i, armor.to_i)
    end
    @boss = {}
    input do |line|
      what, value = line.split(": ")
      value = value.to_i
      if what == "You"
        @you = value
      else
        what = what.downcase.gsub(" ", "_").to_sym
        @boss[what] = value
      end
    end
    debug { "You: #{@you} Boss: #{@boss.inspect}\n" }
  end
  def loadouts
    weapons = @shop[:weapons].combination(1).to_a
    armor = (0..1).flat_map {|n| @shop[:armor].combination(n).to_a }
    rings = (0..2).flat_map {|n| @shop[:rings].combination(n).to_a }
    weapons.product(armor, rings).map(&:flatten)
  end
  def cost(items)
    items.sum(&:cost)
  end
  def hits_to_kill(hit_points, damage, armor)
    hit_points.ceildiv([damage - armor, 1].max)
  end
  def win?(items)
    boss_dies = hits_to_kill(@boss[:hit_points], items.sum(&:damage), @boss[:armor])
    you_die = hits_to_kill(@you, @boss[:damage], items.sum(&:armor))
    boss_dies <= you_die # Player always goes first, so wins any tie
  end
  def part1
    parse
    loadouts.select {|items| win?(items) }.map {|items| cost(items) }.min
  end
  def part2
    parse
    loadouts.reject {|items| win?(items) }.map {|items| cost(items) }.max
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
