# frozen_string_literal: true

require_relative "../../lib/studio"

# 14 — Sage Dot Chase
# A 16x28 botanical dot matrix on light sage paper where 1-11 staggered chase paths
# alternate between straight 90-degree runs and irregular stair-step kinks.

COLS = 16
ROWS = 28
MARGIN_X = 18.0
MARGIN_Y = 28.0

BG_SAGE = "#dde6d6"
BASE_DOT_COLOR = "#b7c5ae"
BASE_RADIUS = 2.65
HEAD_RADIUS = 4.35
MAX_RADIUS = 4.8

LOOP_DURATION = 12.0
STEP_DT = 0.09
TRAIL_LIFE = 1.72

DIRS = [
  [0, 1],   # right
  [1, 0],   # down
  [0, -1],  # left
  [-1, 0]   # up
].freeze

PATH_SPECS = [
  {
    key: :path_terracotta,
    color: "#d9532f",
    start: [2, 2],
    dir: 0,
    start_t: 0.0,
    end_t: 6.8
  },
  {
    key: :path_teal,
    color: "#1f6f5b",
    start: [25, 13],
    dir: 3,
    start_t: 0.4,
    end_t: 7.4
  },
  {
    key: :path_ochre,
    color: "#d99b26",
    start: [7, 13],
    dir: 2,
    start_t: 1.0,
    end_t: 8.0
  },
  {
    key: :path_rust,
    color: "#b8442a",
    start: [19, 2],
    dir: 0,
    start_t: 1.7,
    end_t: 8.5
  },
  {
    key: :path_pine,
    color: "#2f7d4b",
    start: [3, 10],
    dir: 1,
    start_t: 2.3,
    end_t: 8.9
  },
  {
    key: :path_amber,
    color: "#e08222",
    start: [25, 11],
    dir: 2,
    start_t: 2.9,
    end_t: 9.3
  },
  {
    key: :path_slate_teal,
    color: "#2b5c6b",
    start: [13, 14],
    dir: 2,
    start_t: 3.4,
    end_t: 9.6
  },
  {
    key: :path_coral_clay,
    color: "#c96045",
    start: [4, 12],
    dir: 1,
    start_t: 3.9,
    end_t: 9.8
  },
  {
    key: :path_moss,
    color: "#4e7a3d",
    start: [5, 7],
    dir: 0,
    start_t: 4.3,
    end_t: 10.0
  },
  {
    key: :path_marigold,
    color: "#c7881c",
    start: [21, 12],
    dir: 3,
    start_t: 4.7,
    end_t: 10.1
  },
  {
    key: :path_plum_ink,
    color: "#7a3e54",
    start: [24, 14],
    dir: 3,
    start_t: 5.0,
    end_t: 10.15
  }
].freeze

def in_bounds?(row, col)
  row >= 0 && row < ROWS && col >= 0 && col < COLS
end

def adjacent_to_recent?(row, col, recent)
  return false if recent.length < 2

  # Skip the immediate parent (recent.last) and check earlier steps to prevent tight 1-cell U-turns.
  recent[0...-1].last(5).any? do |prev_idx|
    pr = prev_idx / COLS
    pc = prev_idx % COLS
    (row - pr).abs + (col - pc).abs == 1
  end
end

def score_candidate(row, col, cur_dir, new_dir, mode, rng, recent, all_visited)
  return nil unless in_bounds?(row, col)

  idx = row * COLS + col
  score = rng.rand * 0.35

  # Strongly avoid self-overlap and tight 1-cell U-turn pockets.
  score -= 120.0 if recent.include?(idx)
  score -= 45.0 if adjacent_to_recent?(row, col, recent)
  score -= 8.0 if all_visited.include?(idx)

  # Keep paths mostly off the outer rim and bias gently toward the central safe zone.
  score -= 8.0 if row.zero? || row == ROWS - 1 || col.zero? || col == COLS - 1
  score += 1.6 if row.between?(6, 20) && col.between?(3, 12)

  # Look ahead 1 more step in `new_dir` so paths don't walk into dead-end corners.
  dr, dc = DIRS[new_dir]
  score += 3.5 if in_bounds?(row + dr, col + dc) && !recent.include?((row + dr) * COLS + (col + dc))

  score += if mode == :straight
             new_dir == cur_dir ? 10.0 : 0.0
           else
             new_dir == cur_dir ? -4.0 : 7.0
           end

  score
end

def choose_next_step(row, col, dir, mode, rng, recent, all_visited)
  opposite = (dir + 2) % 4
  candidates = (0..3).reject { |d| d == opposite }

  best_choice = nil
  best_score = -Float::INFINITY

  candidates.each do |d|
    dr, dc = DIRS[d]
    nr = row + dr
    nc = col + dc
    s = score_candidate(nr, nc, dir, d, mode, rng, recent, all_visited)
    next unless s && s > best_score

    best_score = s
    best_choice = [nr, nc, d]
  end

  best_choice
end

def build_chase_hits(spec, rng)
  total_steps = ((spec[:end_t] - spec[:start_t]) / STEP_DT).floor + 1
  row, col = spec[:start]
  dir = spec[:dir]

  mode = :straight
  segment_left = rng.rand(5..8)
  recent = []
  all_visited = {}
  hits = []

  total_steps.times do |step|
    idx = row * COLS + col
    hits << { idx:, color: spec[:color], hit_time: spec[:start_t] + step * STEP_DT }

    recent << idx
    recent.shift if recent.length > 26
    all_visited[idx] = true

    break if step == total_steps - 1

    if segment_left <= 0
      mode = (mode == :straight ? :kink : :straight)
      segment_left = (mode == :straight ? rng.rand(4..8) : rng.rand(2..4))
    end

    next_step = choose_next_step(row, col, dir, mode, rng, recent, all_visited)
    break unless next_step

    row, col, next_dir = next_step
    dir = next_dir
    segment_left -= 1
  end

  hits
end

def dot_appearance(active_hits)
  return [BASE_RADIUS, BASE_DOT_COLOR] if active_hits.empty?

  if active_hits.length == 1
    hit = active_hits.first
    s = hit[:strength]
    color = Studio::Color.lerp(hit[:color], BASE_DOT_COLOR, 1.0 - s, space: :oklab)
    radius = BASE_RADIUS + (HEAD_RADIUS - BASE_RADIUS) * (s**1.4)
    return [radius, color]
  end

  ordered = active_hits.sort_by { |h| -h[:strength] }
  primary = ordered[0]
  secondary = ordered[1]
  s1 = primary[:strength]
  s2 = secondary[:strength]

  mix_u = s2 / (s1 + s2)
  blended = Studio::Color.lerp(primary[:color], secondary[:color], mix_u, space: :oklab)
  lifted = Studio::Color.tint(blended, 0.14 * s1)
  color = Studio::Color.lerp(lifted, BASE_DOT_COLOR, 1.0 - s1, space: :oklab)
  radius = [BASE_RADIUS + (HEAD_RADIUS - BASE_RADIUS) * (s1**1.4) + 0.45 * s2, MAX_RADIUS].min
  [radius, color]
end

Studio.sketch(preset: :reel, on: BG_SAGE, grain: 0.03, seed: 1401) do |stage|
  grid_points = stage.grid(cols: COLS, rows: ROWS, margin_x: MARGIN_X, margin_y: MARGIN_Y)
  hits_by_cell = Array.new(grid_points.length) { [] }

  PATH_SPECS.each do |spec|
    path_rng = stage.rng(spec[:key])
    build_chase_hits(spec, path_rng).each do |hit|
      hits_by_cell[hit[:idx]] << hit
    end
  end

  base_dot = circle(BASE_RADIUS).colored(BASE_DOT_COLOR)

  nothing.animate(every: LOOP_DURATION) do |_picture, t|
    sec = t * LOOP_DURATION
    dots = grid_points.map do |pt|
      active = []
      hits_by_cell[pt.idx].each do |hit|
        age = (sec - hit[:hit_time]) % LOOP_DURATION
        next if age >= TRAIL_LIFE

        u = age / TRAIL_LIFE
        strength = (1.0 - u)**1.25
        active << { color: hit[:color], strength: }
      end

      if active.empty?
        base_dot.move(right: pt.x, down: pt.y)
      else
        radius, color = dot_appearance(active)
        circle(radius).colored(color).move(right: pt.x, down: pt.y)
      end
    end

    Studio.compose(dots)
  end
end
