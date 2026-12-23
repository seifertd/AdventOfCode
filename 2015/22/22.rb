class Solution
  def self.deep_dup(obj)
    case obj
    when Hash
      obj.each_with_object(obj.dup.clear) { |(k, v), res| res[deep_dup(k)] = deep_dup(v) }
    when Array
      obj.dup.map! { |v| deep_dup(v) }
    when Module, Method, UnboundMethod
      obj
    else
      begin
        obj.dup
      rescue TypeError
        obj
      end
    end
  end
  Spell = Struct.new(:name, :cost, :damage, :armor, :healing, :mana, :turns) do
    def inspect
      to_s
    end
    def to_s
      "Spell: #{self.name} cost=#{self.cost} damage=#{self.damage} armor=#{self.armor} healing=#{self.healing} mana=#{self.mana} turns=#{self.turns}"
    end
  end
  def parse
    @spells = [
      Spell.new("Magic Missile", 53, 4, 0, 0, 0, 0),
      Spell.new("Drain", 73, 2, 0, 2, 0, 0),
      Spell.new("Shield", 113, 0, 7, 0, 0, 6),
      Spell.new("Poison", 173, 3, 0, 0, 0, 6),
      Spell.new("Recharge", 229, 0, 0, 0, 101, 5)
    ]
    @boss = {}
    input do |line|
      what, value = line.split(": ")
      if what == "You"
        hp, mana = value.split('/').map(&:to_i)
        @you = {hp:, mana:, spent: 0, armor: 0}
      elsif what == "Hit Points"
        @boss[:hp] = value.to_i
      elsif what == "Damage"
        @boss[:damage] = value.to_i
      else
        raise "Could not deal with line: #{line}"
      end
    end
    debug { "YOU: #{@you.inspect} BOSS: #{@boss.inspect} SPELLS: #{@spells.size}\n" }
  end
  def apply_timed_spells(state)
    # reset armor
    state[:you][:armor] = 0
    # PLAYER TURN
    state[:active].each do |act_sp|
      state[:you][:armor] += act_sp.armor
      state[:you][:mana] += act_sp.mana
      state[:boss][:hp] -= act_sp.damage
      act_sp.turns -= 1
      #debug { "Applied Active Spell: #{act_sp}: YOU: #{state[:you].inspect} BOSS: #{state[:boss].inspect}\n" }
    end
    state[:active].delete_if {|sp| sp.turns <= 0}
  end
  def check_victory(state)
    if state[:boss][:hp] <= 0
      debug { " -> Boss is dead: #{state[:boss].inspect}\n" }
      true
    else
      false
    end
  end
  def check_defeat(state)
    if state[:you][:hp] <= 0
      debug { " -> You are dead: #{state[:you].inspect}\n" }
      true
    else
      false
    end
  end
  def cast_spell(new_state, spell)
    new_state[:you][:mana] -= spell.cost
    new_state[:you][:spent] += spell.cost
    if spell.turns == 0
      new_state[:you][:hp] += spell.healing
      new_state[:boss][:hp] -= spell.damage
    else
      new_state[:active] << spell.dup
    end
    #debug { "CAST: #{spell} STATE: #{new_state.inspect}\n" }
    true
  end
  def part1
    run
  end
  def part2
    run(true)
  end
  def run(hard_mode = false)
    parse
    queue = [{you: Solution.deep_dup(@you), boss: Solution.deep_dup(@boss), active: []}]
    seen_states = Set.new
    min_cost = Float::INFINITY
    while !queue.empty?
      debug { "QUEUE: #{queue.size} min_cost: #{min_cost}\n" }
      state = queue.shift
      next if seen_states.include?(state)
      next if state[:you][:spent] > min_cost
      seen_states << state
      state = Solution.deep_dup(state)

      # PLAYER TURN
      #debug { "-- Player turn --\n" }
      if hard_mode
        state[:you][:hp] -= 1
        if check_defeat(state)
          next
        end
      end

      apply_timed_spells(state)
      if check_victory(state)
        min_cost = [min_cost, state[:you][:spent]].min
        next
      end

      @spells.each do |spell|
        next if state[:you][:mana] < spell.cost
        next if state[:active].any?{|os| os.name == spell.name }
        new_state = Solution.deep_dup(state)
        cast_spell(new_state, spell)
        if check_victory(new_state)
          min_cost = [min_cost, new_state[:you][:spent]].min
          next
        end
        # Boss Turn
        #debug { "-- Boss turn --\n" }
        apply_timed_spells(new_state)
        if check_victory(new_state)
          min_cost = [min_cost, new_state[:you][:spent]].min
          next
        end
        new_state[:you][:hp] -= [new_state[:boss][:damage] - new_state[:you][:armor], 1].max
        new_state[:you][:armor] = 0
        #debug { "  YOU: #{new_state[:you]} BOSS: #{new_state[:boss]}\n" }
        if !check_defeat(new_state)
          queue << new_state if !seen_states.include?(new_state) && new_state[:you][:spent] < min_cost
        end
      end
    end
    min_cost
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
