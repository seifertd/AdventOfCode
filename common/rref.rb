module RREF
  def self.solve(system)
    rows = system.map { |row| row.map { |val| val.to_r } }
    m = system.size
    n = system[0].size
    pivot_row = 0
    (0...n - 1).each do |col|
      break if pivot_row >= m
      nonzero_row = (pivot_row...m).find { |r| rows[r][col] != 0 }
      next unless nonzero_row
      rows[pivot_row], rows[nonzero_row] = rows[nonzero_row], rows[pivot_row]
      pivot_val = rows[pivot_row][col]
      rows[pivot_row].map! { |val| val / pivot_val }

      (0...m).each do |r|
        next if r == pivot_row
        factor = rows[r][col]
        next if factor == 0
        (col...n).each do |c|
          rows[r][c] -= factor * rows[pivot_row][c]
        end
      end
      pivot_row += 1
    end
    rows
  end
end
