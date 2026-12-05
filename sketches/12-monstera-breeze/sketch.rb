# frozen_string_literal: true

require_relative "../../lib/studio"

# --- Tunable Parameters (edit live & save to hot-reload) -------------------
PAPER        = [270, 480].freeze
BACKGROUND   = "#f7f4ee" # Warm soft off-white (minimal, no floor or shadow)
LEAF_LIGHT   = "#547a32" # Closer / sunlit left plane of the curved leaf
LEAF_SHADE   = "#456828" # Subtly shaded / foreshortened right plane across the midrib fold
STEM_COLOR   = "#4c702d" # Calm olive-moss petiole stem
MIDRIB_COLOR = "#71994b" # Thin muted lighter green along the central spine

LOOP_SECONDS = 10.5      # 315 frames @ 30 fps (0.5s stillness + 10.0s gentle rocking)
STILL_END    = 0.5 / LOOP_SECONDS

# 3D houseplant posture (natural 3/4 view + gentle botanical arch & V-cupping)
CAM_Z          = 480.0
REST_PITCH_DEG = 24.0    # Tilts top gently away/upward so blade foreshortens naturally
REST_YAW_DEG   = 24.0    # Turns leaf to a 3/4 houseplant angle (left closer, right receding)
REST_ROLL_DEG  = -5.0    # Subtle organic lean to the left

# Subtle 3D breeze motion amplitudes
STEM_BEND_PX = 8.0       # Soft leftward stem deflection at peak breeze
BREEZE_ROLL  = 3.2       # Gentle leftward tilt
BREEZE_YAW   = 5.2       # Subtle 3D turn catching the breeze
BREEZE_PITCH = 1.6       # Soft pitch nod along the leaf arch

# Anchor geometry in world space (origin [0, 0] is canvas center; +y is down)
STEM_BASE_X  = 16.0      # Natural rightward stem stance balancing the 3/4 leaf angle
STEM_BASE_Y  = 254.0     # Anchored below bottom edge (y = +240) so sway never reveals a gap
JUNCTION_X   = 12.0      # Where the petiole meets the basal sinus of the leaf
JUNCTION_Y   = 56.0      # Leaf sits comfortably in the 9:16 safe zone
TAU          = 2.0 * Math::PI

# --- Helpers ---------------------------------------------------------------
# Preserves world coordinates because Asobi#path centers its bounding box at [0, 0].
def world_path(points, closed: false, smooth: false)
  pts = points.map { |x, y| [Float(x), Float(y)] }
  cx = pts.map(&:first).minmax.sum / 2.0
  cy = pts.map(&:last).minmax.sum / 2.0
  path(pts, closed:, smooth:).move(right: cx, down: cy)
end

def cubic_bezier(p0, p1, p2, p3, steps)
  (1..steps).map do |i|
    s = i.to_f / steps
    u = 1.0 - s
    u2 = u * u
    s2 = s * s
    [
      u2 * u * p0[0] + 3.0 * u2 * s * p1[0] + 3.0 * u * s2 * p2[0] + s2 * s * p3[0],
      u2 * u * p0[1] + 3.0 * u2 * s * p1[1] + 3.0 * u * s2 * p2[1] + s2 * s * p3[1]
    ]
  end
end

def quad_bezier(p0, p1, p2, steps)
  (0..steps).map do |i|
    s = i.to_f / steps
    u = 1.0 - s
    [
      u * u * p0[0] + 2.0 * u * s * p1[0] + s * s * p2[0],
      u * u * p0[1] + 2.0 * u * s * p1[1] + s * s * p2[1]
    ]
  end
end

# Samples a sequence of [c1, c2, end_pt] cubic segments from +start_pt+ into dense polyline points.
def sample_beziers(start_pt, segments, steps: 18)
  pts = [start_pt]
  cur = start_pt
  segments.each do |c1, c2, target|
    pts.concat(cubic_bezier(cur, c1, c2, target, steps))
    cur = target
  end
  pts
end

# Builds a tapered polygon along +spine+, with optional root taper at s = 0.
def tapered_ribbon(spine, start_hw:, end_hw:, root_hw: nil)
  last_idx = spine.length - 1
  left_edge = []
  right_edge = []

  spine.each_with_index do |(px, py), idx|
    s = idx.to_f / last_idx
    half_w = if root_hw && s < 0.08
               t = s / 0.08
               root_hw + (start_hw - root_hw) * t
             else
               start_hw + (end_hw - start_hw) * s
             end
    prev = spine[[idx - 1, 0].max]
    nxt  = spine[[idx + 1, last_idx].min]
    dx = nxt[0] - prev[0]
    dy = nxt[1] - prev[1]
    len = Math.hypot(dx, dy)
    nx = -dy / len
    ny = dx / len
    left_edge << [px + nx * half_w, py + ny * half_w]
    right_edge << [px - nx * half_w, py - ny * half_w]
  end

  left_edge + right_edge.reverse
end

# Builds raw 2D points for a smooth curved fenestration slit with a rounded inner U-cap.
def fenestration_slit_pts(inner_pt, ctrl_pt, outer_pt, inner_r: 3.0, outer_hw: 5.2, steps: 16)
  spine = quad_bezier(inner_pt, ctrl_pt, outer_pt, steps)
  last_idx = spine.length - 1
  left_edge = []
  right_edge = []

  spine.each_with_index do |(px, py), idx|
    s = idx.to_f / last_idx
    flare = 1.2 * (((s - 0.68).clamp(0.0, 1.0) / 0.32)**2)
    half_w = inner_r + (outer_hw - inner_r) * (s**0.85) + flare
    prev = spine[[idx - 1, 0].max]
    nxt  = spine[[idx + 1, last_idx].min]
    dx = nxt[0] - prev[0]
    dy = nxt[1] - prev[1]
    len = Math.hypot(dx, dy)
    nx = -dy / len
    ny = dx / len
    left_edge << [px + nx * half_w, py + ny * half_w]
    right_edge << [px - nx * half_w, py - ny * half_w]
  end

  dx0 = spine[1][0] - spine[0][0]
  dy0 = spine[1][1] - spine[0][1]
  base_ang = Math.atan2(dy0, dx0)
  cap = (1..7).map do |k|
    ang = base_ang - Math::PI / 2.0 - (Math::PI * k / 8.0)
    [
      spine[0][0] + Math.cos(ang) * inner_r,
      spine[0][1] + Math.sin(ang) * inner_r
    ]
  end

  left_edge + right_edge.reverse + cap
end

# Builds raw 2D points for an angled oval inner fenestration hole.
def inner_hole_pts(cx, cy, rx, ry, angle_deg)
  rad = angle_deg * Math::PI / 180.0
  cos_a = Math.cos(rad)
  sin_a = Math.sin(rad)
  (0...18).map do |i|
    theta = TAU * i / 18.0
    lx = rx * Math.cos(theta)
    ly = ry * Math.sin(theta)
    [cx + lx * cos_a - ly * sin_a, cy + lx * sin_a + ly * cos_a]
  end
end

# Natural 3D botanical leaf surface curvature (pinned to z = 0 at basal sinus [0, 0]).
def surface_z(x, y)
  ny_pos = (-y / 170.0).clamp(0.0, 1.0)
  arch = 16.0 * Math.sin(Math::PI * ny_pos) - 14.0 * (ny_pos**2.2)
  cup = 0.0022 * x * x
  arch + cup
end

# Projects a local leaf-space point through 3D botanical curvature, pitch/yaw/roll, and perspective.
def project_3d_point(x, y, state)
  ny = (-y / 170.0).clamp(0.0, 1.0)
  flex = 1.0 + 0.35 * ny
  px = (REST_PITCH_DEG + state[:d_pitch] * flex) * Math::PI / 180.0
  py = (REST_YAW_DEG + state[:d_yaw] * flex) * Math::PI / 180.0
  rz = (REST_ROLL_DEG + state[:d_roll] * flex) * Math::PI / 180.0
  z = surface_z(x, y)

  y1 = y * Math.cos(px) - z * Math.sin(px)
  z1 = y * Math.sin(px) + z * Math.cos(px)

  x2 = x * Math.cos(py) + z1 * Math.sin(py)
  z2 = -x * Math.sin(py) + z1 * Math.cos(py)

  x3 = x2 * Math.cos(rz) - y1 * Math.sin(rz)
  y3 = x2 * Math.sin(rz) + y1 * Math.cos(rz)

  persp = CAM_Z / (CAM_Z - z2)
  [state[:ox] + x3 * persp, state[:oy] + y3 * persp]
end

def project_3d_poly(pts, state)
  pts.map { |x, y| project_3d_point(x, y, state) }
end

# Quintic smootherstep (zero 1st & 2nd derivatives at endpoints) for calm easing.
def smootherstep(x)
  c = x.clamp(0.0, 1.0)
  c * c * c * (c * (c * 6.0 - 15.0) + 10.0)
end

# Smooth envelope: completely still for 0.5s, then 10.0s gentle leftward rocking settling back to rest.
def breeze_envelope(t)
  return 0.0 if t <= STILL_END || t >= 1.0

  u = (t - STILL_END) / (1.0 - STILL_END)
  rise = smootherstep(u / 0.14)
  fall = smootherstep((1.0 - u) / 0.18)
  sway = 0.58 + 0.42 * Math.sin(TAU * 3.0 * u - 0.45) * (1.0 - 0.20 * u)
  rise * fall * sway
end

# Secondary gentle blade lag relative to the flexing stem.
def leaf_lag_envelope(t)
  return 0.0 if t <= STILL_END || t >= 1.0

  u = (t - STILL_END) / (1.0 - STILL_END)
  rise = smootherstep((u - 0.02) / 0.16)
  fall = smootherstep((1.0 - u) / 0.16)
  sway = 0.52 + 0.48 * Math.sin(TAU * 3.0 * u - 1.05) * (1.0 - 0.20 * u)
  rise * fall * sway
end

# --- Traditional Deep-Cut Monstera Geometry (Basal Sinus at [0, 0]) -------
BLADE_START = [0.0, 0.0].freeze
BLADE_SEGMENTS = [
  [[-16.0, 28.0], [-56.0, 32.0], [-78.0, 4.0]],
  [[-92.0, -18.0], [-96.0, -56.0], [-84.0, -96.0]],
  [[-72.0, -132.0], [-36.0, -158.0], [-2.0, -170.0]],
  [[32.0, -158.0], [68.0, -130.0], [80.0, -92.0]],
  [[92.0, -52.0], [88.0, -16.0], [72.0, 4.0]],
  [[52.0, 28.0], [16.0, 26.0], [0.0, 0.0]]
].freeze

BLADE_LOCAL_PTS = sample_beziers(BLADE_START, BLADE_SEGMENTS, steps: 18).freeze
FULL_SPINE      = quad_bezier([0.0, 0.0], [-1.5, -84.0], [-2.0, -170.0], 24).freeze
RIGHT_HALF_PTS  = (FULL_SPINE + sample_beziers([-2.0, -170.0], BLADE_SEGMENTS[3..5], steps: 18).drop(1)).freeze

LEFT_SLITS = [
  [[-24.0, -6.0],   [-62.0, -10.0],  [-110.0, -14.0], 2.8, 4.5],
  [[-22.0, -34.0],  [-60.0, -40.0],  [-112.0, -48.0], 3.1, 5.0],
  [[-20.0, -64.0],  [-56.0, -78.0],  [-106.0, -94.0], 3.2, 5.4],
  [[-20.0, -94.0],  [-48.0, -114.0], [-88.0, -138.0], 3.0, 5.2],
  [[-15.0, -124.0], [-30.0, -144.0], [-48.0, -168.0], 2.7, 4.4]
].freeze

RIGHT_SLITS = [
  [[22.0, -14.0],  [58.0, -18.0],  [106.0, -22.0],  2.8, 4.5],
  [[20.0, -42.0],  [56.0, -50.0],  [108.0, -58.0],  3.1, 5.0],
  [[19.0, -72.0],  [52.0, -86.0],  [100.0, -102.0], 3.2, 5.4],
  [[17.0, -102.0], [44.0, -122.0], [80.0, -146.0],  3.0, 5.2],
  [[12.0, -128.0], [26.0, -148.0], [40.0, -172.0],  2.7, 4.4]
].freeze

SLIT_LOCAL_POLYS = (LEFT_SLITS + RIGHT_SLITS).map do |inner_pt, ctrl_pt, outer_pt, inner_r, outer_hw|
  fenestration_slit_pts(inner_pt, ctrl_pt, outer_pt, inner_r:, outer_hw:)
end.freeze

HOLE_LOCAL_POLYS = [
  inner_hole_pts(-11.0, -22.0, 4.2, 2.5, -14.0),
  inner_hole_pts(-10.0, -50.0, 3.8, 2.3, -24.0),
  inner_hole_pts(11.0,  -30.0, 4.0, 2.4,  16.0),
  inner_hole_pts(10.0,  -58.0, 3.6, 2.2,  24.0)
].freeze

MIDRIB_SPINE     = quad_bezier([0.0, -1.5], [-1.5, -84.0], [-2.0, -165.0], 24).freeze
MIDRIB_LOCAL_PTS = tapered_ribbon(MIDRIB_SPINE, start_hw: 1.6, end_hw: 0.25, root_hw: 0.4).freeze

# Builds a slender tapered stem polygon from the anchored base to the flexing apex.
def build_stem(apex_x, apex_y, env)
  p0 = [STEM_BASE_X, STEM_BASE_Y]
  p1 = [STEM_BASE_X - 1.0 - STEM_BEND_PX * 0.25 * env, STEM_BASE_Y - 64.0]
  p2 = [apex_x + 2.0 + STEM_BEND_PX * 0.25 * env, apex_y + 64.0]
  p3 = [apex_x, apex_y - 4.0]

  spine = [p0] + cubic_bezier(p0, p1, p2, p3, 24)
  world_path(tapered_ribbon(spine, start_hw: 3.3, end_hw: 2.0), closed: true, smooth: false)
    .colored(STEM_COLOR)
end

monstera = nothing.animate(every: LOOP_SECONDS) do |_picture, t|
  env = breeze_envelope(t)
  lag = leaf_lag_envelope(t)

  apex_x = JUNCTION_X - STEM_BEND_PX * env
  apex_y = JUNCTION_Y + 0.015 * (STEM_BEND_PX * env)**2

  state = {
    ox: apex_x,
    oy: apex_y,
    d_roll: -(BREEZE_ROLL * env + 1.0 * lag),
    d_yaw: BREEZE_YAW * env + 1.8 * lag,
    d_pitch: BREEZE_PITCH * lag - 0.8 * env
  }

  stem_art    = build_stem(apex_x, apex_y, env)
  blade_light = world_path(project_3d_poly(BLADE_LOCAL_PTS, state), closed: true, smooth: false).colored(LEAF_LIGHT)
  blade_shade = world_path(project_3d_poly(RIGHT_HALF_PTS, state), closed: true, smooth: false).colored(LEAF_SHADE)
  slits_art   = SLIT_LOCAL_POLYS.map do |pts|
    world_path(project_3d_poly(pts, state), closed: true, smooth: false).colored(BACKGROUND)
  end.reduce(:+)
  holes_art = HOLE_LOCAL_POLYS.map do |pts|
    world_path(project_3d_poly(pts, state), closed: true, smooth: false).colored(BACKGROUND)
  end.reduce(:+)
  midrib_art = world_path(project_3d_poly(MIDRIB_LOCAL_PTS, state), closed: true, smooth: false).colored(MIDRIB_COLOR)

  stem_art + blade_light + blade_shade + slits_art + holes_art + midrib_art
end

show monstera, on: BACKGROUND, paper: PAPER, grain: false
