# frozen_string_literal: true

require_relative "../../lib/studio"

SEED         = 7101
LOOP_SECONDS = 6.0

GALLERY_BG   = "#FAF7F2"
BRASS_COLOR  = "#9B7B3E"
PIN_COLOR    = "#6B5224"

CHIPS_WARM = %w[#D96B43 #2E5A6B #E2B34B #3A3633 #8FA68E].freeze
CHIPS_COOL = %w[#264653 #2A9D8F #E9C46A #E76F51 #4A443F].freeze

TZ_ARCH = Studio::Materials.terrazzo(
  color:       "#F2ECE1",
  chip_colors: CHIPS_WARM,
  density:     0.65,
  chip_scale:  0.85,
  seed:        711
)

TZ_SEMI = Studio::Materials.terrazzo(
  color:       "#E7DFD2",
  chip_colors: CHIPS_COOL,
  density:     0.60,
  chip_scale:  0.80,
  seed:        712
)

TZ_RECT = Studio::Materials.terrazzo(
  color:       "#F5EFE6",
  chip_colors: CHIPS_WARM,
  density:     0.62,
  chip_scale:  0.85,
  seed:        713
)

TZ_PILL = Studio::Materials.terrazzo(
  color:       "#EAE3D5",
  chip_colors: CHIPS_COOL,
  density:     0.58,
  chip_scale:  0.82,
  seed:        714
)

TZ_WORLD_DISC = Studio::Materials.terrazzo(
  color:       "#EFE6D8",
  chip_colors: CHIPS_WARM,
  space:       :world,
  density:     0.72,
  chip_scale:  1.15,
  seed:        719
)

def semicircle_art(radius)
  pts = Studio::Geometry.arc_points(radius, radius, start_deg: 0.0, end_deg: 180.0, steps: 24)
  Studio::Geometry.world_path(pts, smooth: false, closed: true)
end

def rod_line(p0, p1)
  Studio::Geometry.world_path([p0, p1]).outlined(BRASS_COLOR, width: 1.8)
end

Studio.sketch(
  preset:   :square,
  on:       GALLERY_BG,
  seed:     SEED,
  controls: false
) do |stage|
  arch_slab = stage.with_material(TZ_ARCH, stroke: "#3A3633", stroke_width: 1.6) do
    Studio::Geometry.arch(48.0, 58.0)
  end
  semi_slab = stage.with_material(TZ_SEMI, stroke: "#3A3633", stroke_width: 1.6) do
    semicircle_art(32.0)
  end
  rect_slab = stage.rect(cx: 0.0, cy: 0.0, width: 52.0, height: 34.0, rx: 8.0,
                         fill: TZ_RECT, stroke: "#3A3633", stroke_width: 1.6)
  pill_slab = stage.with_material(TZ_PILL, stroke: "#3A3633", stroke_width: 1.6) do
    Studio::Geometry.pill(62.0, 26.0)
  end

  ceiling_stem = rod_line([0.0, -172.0], [0.0, -138.0])
  ceiling_pin = circle(3.2).colored(PIN_COLOR).move(up: 138.0)

  nothing.animate(every: LOOP_SECONDS) do |_pic, t|
    theta = Studio::Ease::TAU * t
    top_tilt = Math.sin(theta) * 10.0
    left_tilt = Math.sin(theta + 1.1) * 14.0
    right_tilt = Math.sin(theta - 0.8) * 12.0

    # Top bar pivots around (0, -138)
    l_end = Studio::Geometry.rotate_point([-86.0, -126.0], top_tilt, pivot: [0.0, -138.0])
    r_end = Studio::Geometry.rotate_point([86.0, -148.0], top_tilt, pivot: [0.0, -138.0])
    top_bar = rod_line(l_end, r_end)

    # Left sub-bar pivots around l_end
    left_pivot = [l_end[0], l_end[1] + 22.0]
    left_drop = rod_line(l_end, left_pivot)
    ll_arm = Studio::Geometry.rotate_point([left_pivot[0] - 42.0, left_pivot[1] + 18.0], left_tilt, pivot: left_pivot)
    lr_arm = Studio::Geometry.rotate_point([left_pivot[0] + 42.0, left_pivot[1] + 30.0], left_tilt, pivot: left_pivot)
    left_bar = rod_line(ll_arm, lr_arm)

    hang_arch = [ll_arm[0], ll_arm[1] + 34.0]
    hang_rect = [lr_arm[0], lr_arm[1] + 36.0]
    slab1 = arch_slab.rotate(left_tilt * 0.9).move(right: hang_arch[0], down: hang_arch[1])
    slab3 = rect_slab.rotate(-left_tilt * 0.6).move(right: hang_rect[0], down: hang_rect[1])

    # Right sub-bar
    right_pivot = [r_end[0], r_end[1] + 24.0]
    rl_arm = Studio::Geometry.rotate_point([right_pivot[0] - 42.0, right_pivot[1] + 24.0], right_tilt,
                                           pivot: right_pivot)
    rr_arm = Studio::Geometry.rotate_point([right_pivot[0] + 42.0, right_pivot[1] + 14.0], right_tilt,
                                           pivot: right_pivot)
    right_drop = rod_line(r_end, right_pivot)
    right_bar = rod_line(rl_arm, rr_arm)

    hang_semi = [rl_arm[0], rl_arm[1] + 28.0]
    hang_pill = [rr_arm[0], rr_arm[1] + 36.0]
    slab2 = semi_slab.rotate(right_tilt * 0.85).move(right: hang_semi[0], down: hang_semi[1])
    slab4 = pill_slab.rotate(-right_tilt * 0.7).move(right: hang_pill[0], down: hang_pill[1])

    strings = Studio.compose(
      left_drop,
      right_drop,
      rod_line(ll_arm, hang_arch),
      rod_line(lr_arm, hang_rect),
      rod_line(rl_arm, hang_semi),
      rod_line(rr_arm, hang_pill)
    )
    pivots = [l_end, r_end, left_pivot, right_pivot].map do |px, py|
      circle(2.5).colored(PIN_COLOR).move(right: px, down: py)
    end

    # World-space Chowder cutout window disc gliding in a figure-8 below the mobile
    disc_x = 96.0 * Math.sin(theta)
    disc_y = 104.0 + 14.0 * Math.sin(2.0 * theta)
    world_disc = stage.circle(
      cx:           disc_x,
      cy:           disc_y,
      r:            44.0,
      fill:         TZ_WORLD_DISC,
      stroke:       BRASS_COLOR,
      stroke_width: 2.2,
      stroke_mode:  :separate
    )

    Studio.compose(
      ceiling_stem, top_bar, left_bar, right_bar, strings, ceiling_pin, *pivots,
      slab1, slab2, slab3, slab4, world_disc
    )
  end
end
