require_relative 'priority_queue'

# A* search: finds the cheapest path between two nodes.
#
# Nodes are taken from a priority queue in order of g + h, where g is the cost
# from the start and h estimates the cost left to the goal. A node is queued
# again whenever a cheaper route to it is found.
#
# A node can be anything that works as a Hash key: a Point, an Array of Points, etc.
#
# The grid supplies the problem, and must implement:
#   neighbors(node, path)   - nodes reachable from node in one move, never node
#                             itself. path is the best path to node so far. Define it
#                             as neighbors(node) if path isn't needed: much faster
#                             when paths are long.
#   g_score(from, to)       - cost of moving from one node to its neighbor
#   h_score(from, to, goal) - estimated cost from +to+ (not +from+) to the goal.
#                             Must never overestimate, or the path may not be optimal.
# and may implement:
#   goal?(node, goal)       - custom goal test, in case == on the nodes is not going to work, eg, you are using Point as a node and are stuffing arbitrary data into the z coord ;)
#
# Usage:
#   path = AStar.optimal_path(grid, start, goal)
#   path.size - 1 # number of moves, as path includes both start and goal
#
# Options:
#   all_paths: true  - return an Array of tied best paths, each from goal to start
#   term_proc: proc  - called with (node, path); if truthy, stops and returns that path
#
# Returns [] if the goal can't be reached.
module AStar
  DEBUG = ENV['DEBUG'] && ENV['DEBUG'].include?("astar")
  def self.optimal_path(grid, start, finish, options = {all_paths: false, term_proc: nil})
    queue = PriorityQueue.new.insert(PriorityQueue::Entry.new(0, start))
    cost_to = Hash.new{|h,k| h[k] = Float::INFINITY}
    # Best predecessors of each node. The first is the one used to build its path.
    prev = Hash.new{|h,k| h[k] = Array.new}
    wants_path = grid.method(:neighbors).arity != 1
    cost_to[start] = 0
    found = false
    steps = 0
    while queue.size > 0
      current = queue.next.item
      at_goal = grid.respond_to?(:goal?) ? grid.goal?(current, finish) : current == finish
      if at_goal
        finish = current
        found = true
        break
      end
      path = build_path(prev, current) if wants_path || options[:term_proc]
      if options[:term_proc] && options[:term_proc].call(current, path)
        return path
      end
      neighbors = wants_path ? grid.neighbors(current, path) : grid.neighbors(current)
      for n in neighbors
        raise "NEIGHBER IS SAME AS CURRENT" if current.eql?(n)
        new_cost = cost_to[current] + grid.g_score(current, n)
        if new_cost <= cost_to[n]
          prev[n] << current
          if new_cost < cost_to[n]
            cost_to[n] = new_cost
            prev[n] = [current] # cheaper route, so drop the old predecessors
            priority = new_cost + grid.h_score(current, n, finish)
            queue.insert(PriorityQueue::Entry.new(priority, n))
          end
        end
      end
      if DEBUG
        if steps % 1000 == 0
          puts "ASTAR: steps: #{steps} queue size: #{queue.size}, best path terminus: #{current}"
        end
        steps += 1
      end
    end
    if found
      if !options[:all_paths]
        build_path(prev, finish)
      else
        paths = [[finish]]
        while paths.any?{|p| p.last != start}
          numpaths = paths.size
          numpaths.times do |pidx|
            path = paths[pidx]
            curr = path.last
            origpath = path.dup
            prev[curr].each.with_index do |n, nidx|
              if nidx == 0
                path << n
              else
                newpath = origpath.dup
                newpath << n
                paths << newpath
              end
            end
          end
        end
        paths
      end
    else
      []
    end
  end

  # Follow first predecessors back from node, returning the path from the start to node
  def self.build_path(prev, node)
    path = [node]
    while node = prev[node].first
      path << node
    end
    path.reverse
  end
  private_class_method :build_path
end
