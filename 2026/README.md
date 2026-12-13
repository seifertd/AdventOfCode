Advent of Code 2026 solutions in ruby. If you don't want your try
at a solution to be spoiled, don't look at this code.

All code can be run as follows:

```bash
# Run the Part 1 code against the sample input
ruby 01.rb part1 sample.txt
# Run part 2 solution against the sample input
ruby 01.rb part2 sample.txt
```

Per the request of the AoC authors, I will not be publishing
my inputs for the puzzles.

Many of the solutions use utility code found in the `common`
directory that is at the same level as the year directories.
Be sure when you run such solutions that the common directory
can be found relative to the code correctly. If you checkout
this entire git repo, you will create a proper strucure

```
├── 2025
│   ├── 01
│   ├── 02
│   ├── 03
...
│   ├── 21
│   ├── 22
│   ├── 23
│   ├── 24
│   └── 25
└── common
```

Some solutions support detailed DEBUG output, but be careful, this
can spew tons of output if run against the full input

```bash
DEBUG=true ruby 06.rb part1 sample.txt
```

* Day 1
  * Part 1: Build a hash of counts, sort it, grab the top 3 entries, multiply the keys together
  * Part 2: Same as part 1, but reverse sort it

* Day 2
  * Trick for both parts is to figure out how to efficiently calculate the distance of each waypoint
    without having to maintain tons of state like current index in the waypoint pattern. I decided to
    compute the index of the next waypoint in the pattern. The distance is then just the index, but if
    the index is 0, the distance is 6 (since you "wrap around" to the next r). Then you can rotate the
    waypoint pattern around that index so that the calculation is the same for the next waypoint. Ruby
    has a handy method to do just that called `rotate!` on the Array object
  * Part 2: instead of just walking the waypoint "program", find all uniq waypoints in the program, 
    remove the one with the largest distance, do the pattern index rotation thing and repeat until the
    program is empty.

* Day 3  
  * Part 1: calculating axis aligned squares is easy, just iterate over each point, treat it as the top left corner of a square and calculate all possible squares there.
  * Part 2: this stumped me overnight. The trick was realizing the defintion of "square" here is shapes with equal taxi distance sides. Then be careful to not generate duplicates by rotating in the same way at each top left anchor point and prune agressively. Even so, the fans on my laptop started whirring. I'm sure there is a more elegant way.

* Day 4: Took a full week and some hints to get this one. All week I was
  thinking about heuristics: a pattern like such is length 1, etc. That
  works fine with the sample, but even then, there were two barcodes that
  I couldn't figure out a heuristic. I then asked AI for a hint (no solution)
  and it suggested brute force. You should always try to brute force
  first, not sure why I spun my wheels so long ... anyway ...
  * Part 1: Just find all repeated permutations of the 6 colors at all 
    lengths from 1 to the size of the barcode you are matching. Ruby's
    Array object has a method for doing this. Some simple code to
    figure out if the generated pattern conforms to the pattern
    made short work of part 1.
  * Part 2: The brute force breaks down of course. However, the method
    for checking if a proposed pattern fits the bar code gave me an idea:
    there are known colors in the bar code, generate patterns that conform
    to that. I just ended up trying each char in the barcode, even if
    it was unknown. Then in the fit function, keep track of unknown
    colors in the pattern and if while checking, they are forced to be
    a specific color, note that. Keep applying the pattern to the barcode
    and if you find a color that doesn't match a previously fitted color,
    that pattern does not work. Super quick.

* Day 5: Another long time thinking about this, though part 1 was relatively easy
  * Part 1: probably inefficient recursive solution that tries all button presses until we exceed 3. Bail fast if a solution is found. This code is not going to work for part 2
  * Part 2: yeah, no, part1 code won't work ... moved on

* Day 6: 
  * Part 1: This was easy once I wrote code to fill an actual unit grid with the lights. This was easy because the 4 corners are the lights with only 2 connections. Pick one, place it at the top left, then find nodes that match the positions going right to left, top to bottom. Then just pritn out the middle coordinate.
  * Part 2: This was likewise easy: take the filled grid, then check that the coordinates of lights 1, 2 and 3 are the same delta away from the target positions. If they are, just take the coordinate of 2026 and move it the same distance. The trick is to realize that the grid fill has 8 possible orientations, depending on what point is chosen as the top left corner and which of the two connections is assumed to be the one leading to the second light in the top row. So you have to try them all until you find the right one and only then apply the transform to the 2026 light. 

* Day 7:
  * Part 1: Easy to find by building up a graph of nodes to dependent
    nodes based on the three edge types, then recursively resolve
    positions until the SHOVEL position is found. Luckily, there
    are no dead ends in the real input.
  * Part 2: The graph of nodes approach does not work because the recursive
  search leads to a cycle. So instead, treat the input as a system of
  linear equations.
    1. X is at x,y => X = (x,y)
    2. X is d from Y => X - Y = d
    3. X is between A and B => 2X - A - B = 0
  Then build up an index of all equations that mention each variable, and from this find all equations and unknowns that lead from X. Turns out to be a system of equations of size 637 with 730 unknowns, but luckily the solution for X is not one of the free solutions. I had to write a Reduced Row Echelon Form Gauss-Jordan elimination algo. A previous guassian elimination algo I wrote for a previous year turned out to be buggy -- so I removed it and changed the old 2023 solution that had used it to use the new implementation.
