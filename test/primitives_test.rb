# frozen_string_literal: true

# Unit tests for `Studio.compose`, `Studio::Ease`, `Studio::Color`,
# `Studio::Geometry`, `Studio::Layout`, stage/scene layout shortcuts,
# and sequence cache source discovery.
# Run with: `bundle exec rake test` (or `ruby test/primitives_test.rb`).

require "minitest/autorun"
require_relative "../lib/studio"

class PrimitivesTest < Minitest::Test
  class LayoutTestScene < Studio::Sequence::Scene
    def background = "#000000"
    def render(_t) = Asobi.nothing
  end

  def test_compose_handles_empty_pictures_and_motions
    assert_equal Asobi.nothing.to_svg, Studio.compose.to_svg
    assert_equal Asobi.nothing.to_svg, Studio.compose([], nil).to_svg

    dot = Asobi.circle(5).colored("#ffffff")
    assert_equal dot, Studio.compose(dot)
    assert_equal dot, Studio.compose([nil, dot])

    many = Studio.compose(dot, [Asobi.square(4), nil])
    assert_instance_of Asobi::Many, many
    assert_includes many.to_svg, "<circle"
    assert_includes many.to_svg, "<rect"

    m1 = Asobi.circle(5).spin(every: 2)
    m2 = Asobi.square(6).pulse(every: 2)
    combined_motion = Studio.compose(m1, m2)
    assert_instance_of Asobi::Motion, combined_motion
    assert_kind_of Asobi::Art, combined_motion.at(0.5)
  end

  def test_ease_curves_envelopes_and_sequence_alias
    assert_same Studio::Ease, Studio::Sequence::Ease
    assert_in_delta 2.0 * Math::PI, Studio::Ease::TAU, 1e-12

    Studio::Ease::CURVES.each do |curve|
      assert_in_delta 0.0, Studio::Ease.apply(curve, 0.0), 1e-9
      assert_in_delta 1.0, Studio::Ease.apply(curve, 1.0), 1e-9
    end
    assert_raises(ArgumentError) { Studio::Ease.apply(:nope, 0.5) }

    assert_equal 0.0, Studio::Ease.clamp(-1.0)
    assert_equal 5.0, Studio::Ease.clamp(9.0, 1.0, 5.0)
    assert_in_delta 15.0, Studio::Ease.lerp(10, 20, 0.5), 1e-9
    assert_in_delta 5.0, Studio::Ease.remap(5, 5, 5, 5, 10), 1e-9
    assert_in_delta 7.5, Studio::Ease.remap(1.5, 1.0, 2.0, 5.0, 10.0), 1e-9

    assert_in_delta(-0.1, Studio::Ease.wrapped_delta(0.95, 0.05), 1e-9)
    assert_in_delta 1.0, Studio::Ease.periodic_pulse(0.0, 0.0, 0.1, 0.1), 1e-9
    assert_operator Studio::Ease.periodic_pulse(0.96, 0.02, 0.1, 0.1), :>, 0.0

    assert_equal 0.0, Studio::Ease.attack_decay(0.0)
    assert_equal 0.0, Studio::Ease.attack_decay(1.0)
    assert_in_delta 1.0, Studio::Ease.attack_decay(0.20, peak_at: 0.20), 1e-9
    assert_operator Studio::Ease.attack_decay(0.50, peak_at: 0.20), :>, 0.0
    assert_raises(ArgumentError) { Studio::Ease.attack_decay(0.5, peak_at: 0.0) }
    assert_raises(ArgumentError) { Studio::Ease.attack_decay(0.5, peak_at: 1.0) }

    assert_equal "#ff0000", Studio::Sequence::Ease.lerp_color("#ff0000", "#0000ff", 0.0)

    assert_in_delta 0.0, Studio::Ease.in_out_sine(0.0), 1e-9
    assert_in_delta 0.5, Studio::Ease.in_out_sine(0.5), 1e-9
    assert_in_delta 1.0, Studio::Ease.in_out_sine(1.0), 1e-9

    # Shortest-arc angular wrapping across 0/360 and ±180 boundaries.
    assert_in_delta 360.0, Studio::Ease.lerp_angle(350.0, 10.0, 0.5), 1e-9
    assert_in_delta 0.0, Studio::Ease.lerp_angle(10.0, 350.0, 0.5), 1e-9
    assert_in_delta(-180.0, Studio::Ease.lerp_angle(-170.0, 170.0, 0.5), 1e-9)
    assert_in_delta 20.0, Studio::Ease.lerp_angle(0.0, 10.0, 2.0), 1e-9

    # Trapezoidal window envelope with rise, hold, fall, and zero-span edges.
    assert_in_delta 0.0, Studio::Ease.window(0.9, start_s: 1.0, in_s: 0.5, hold_s: 1.0, out_s: 0.5), 1e-9
    assert_in_delta 0.5, Studio::Ease.window(1.25, start_s: 1.0, in_s: 0.5, hold_s: 1.0, out_s: 0.5,
                                                   ease_in: :linear), 1e-9
    assert_in_delta 1.0, Studio::Ease.window(2.0, start_s: 1.0, in_s: 0.5, hold_s: 1.0, out_s: 0.5), 1e-9
    assert_in_delta 0.5, Studio::Ease.window(2.75, start_s: 1.0, in_s: 0.5, hold_s: 1.0, out_s: 0.5,
                                                   ease_in: :linear), 1e-9
    assert_in_delta 0.0, Studio::Ease.window(3.0, start_s: 1.0, in_s: 0.5, hold_s: 1.0, out_s: 0.5), 1e-9
    assert_in_delta 1.0, Studio::Ease.window(1.0, start_s: 1.0, in_s: 0.0, hold_s: 0.5, out_s: 0.0), 1e-9
    assert_raises(ArgumentError) { Studio::Ease.window(0.0, start_s: 0.0, in_s: -0.1) }

    # Quantized frame index and stepped state cadence.
    assert_equal 0, Studio::Ease.frame_index(0.0, 240)
    assert_equal 239, Studio::Ease.frame_index(0.999, 240)
    assert_equal 0, Studio::Ease.frame_index(1.0, 240)
    assert_equal 2, Studio::Ease.stepped_state(0.03, total_frames: 240, hold_frames: 3)
    assert_equal 1, Studio::Ease.stepped_state(0.10, total_frames: 240, hold_frames: 3, states: 7)
    assert_raises(ArgumentError) { Studio::Ease.frame_index(0.0, 0) }
    assert_raises(ArgumentError) { Studio::Ease.stepped_state(0.0, total_frames: 60, hold_frames: 0) }
  end

  def test_color_parsing_blending_sampling_and_ramps
    assert_equal [255, 0, 170], Studio::Color.hex_to_rgb("#f0a")
    assert_equal [17, 34, 51], Studio::Color.hex_to_rgb("#112233")
    assert_raises(ArgumentError) { Studio::Color.hex_to_rgb("xyz") }
    assert_equal "#ff0000", Studio::Color.hsv_to_hex(0, 1.0, 1.0)
    assert_equal "#ff0000", Studio::Color.hsv_to_hex(360, 1.0, 1.0)
    assert_equal "#00ff00", Studio::Color.hsv_to_hex(120, 1.0, 1.0)
    assert_equal "#0000ff", Studio::Color.hsv_to_hex(240, 1.0, 1.0)
    assert_equal "#ffffff", Studio::Color.hsv_to_hex(45, 0.0, 1.0)
    assert_equal "#000000", Studio::Color.hsv_to_hex(180, 1.0, 0.0)
    assert_equal "#ff00ff", Studio::Color.hsv_to_hex(-60, 1.0, 1.0)
    assert_equal "#00ff80", Studio::Color.rgb_to_hex(-5, 300, 128)

    assert_equal "#ff4d6d", Studio::Color.lerp("#ff4d6d", "#00f5d4", 0.0)
    assert_equal "#00f5d4", Studio::Color.lerp("#ff4d6d", "#00f5d4", 1.0)
    assert_match(/\A#[0-9a-f]{6}\z/, Studio::Color.lerp("#ff4d6d", "#00f5d4", 0.5, space: :oklab))
    assert_equal "#808080", Studio::Color.lerp("#000000", "#ffffff", 0.5, space: :rgb)
    assert_raises(ArgumentError) { Studio::Color.lerp("#000000", "#ffffff", 0.5, space: :cmyk) }

    stops = %w[#ff0000 #00ff00 #0000ff]
    assert_equal "#ff0000", Studio::Color.sample(stops, -0.2)
    assert_equal "#00ff00", Studio::Color.sample(stops, 0.5)
    assert_equal "#0000ff", Studio::Color.sample(stops, 1.4)
    assert_equal "#123456", Studio::Color.sample(["#123456"], 0.5)
    assert_raises(ArgumentError) { Studio::Color.sample([], 0.5) }

    ramp = Studio::Color.ramp("#00f5d4")
    assert_equal %i[base shade deep rim highlight], ramp.keys
    assert ramp.frozen?
    ramp.each_value { |hex| assert_match(/\A#[0-9a-f]{6}\z/, hex) }
    assert_match(/\A#[0-9a-f]{6}\z/, Studio::Color.tint("#112233", 0.3))
    assert_match(/\A#[0-9a-f]{6}\z/, Studio::Color.shade("#112233", 0.3))

    pal_a = { sky: "#000000", leaf: "#ff0000" }
    pal_b = { sky: "#ffffff", leaf: "#0000ff" }
    assert_equal pal_a, Studio::Color.lerp_palette(pal_a, pal_b, -0.5)
    assert_equal pal_b, Studio::Color.lerp_palette(pal_a, pal_b, 1.5)
    mid_hash = Studio::Color.lerp_palette(pal_a, pal_b, 0.5, space: :rgb)
    assert_equal "#808080", mid_hash[:sky]
    assert_equal "#800080", mid_hash[:leaf]

    arr_a = %w[#000000 #ff0000 #00ff00]
    arr_b = %w[#ffffff #0000ff]
    mid_arr = Studio::Color.lerp_palette(arr_a, arr_b, 0.5, space: :rgb)
    assert_equal ["#808080", "#800080", "#80ff80"], mid_arr
    assert_raises(ArgumentError) { Studio::Color.lerp_palette([], arr_b, 0.5) }
  end

  def test_geometry_shapes_paths_beziers_and_ribbons
    anchored = Studio::Geometry.world_path([[10, 20], [30, 60]])
    box = anchored.box(Asobi::IDENTITY)
    assert_in_delta 10.0, box.x0, 1.0
    assert_in_delta 30.0, box.x1, 1.0
    assert_in_delta 20.0, box.y0, 1.0
    assert_in_delta 60.0, box.y1, 1.0

    [
      Studio::Geometry.pill(24, 10),
      Studio::Geometry.pill(10, 24),
      Studio::Geometry.pill(10, 10),
      Studio::Geometry.arch(20, 36),
      Studio::Geometry.arch(20, 10),
      Studio::Geometry.diamond(12),
      Studio::Geometry.star_spike(18, 2)
    ].each do |shape|
      assert_kind_of Asobi::Art, shape
      assert_includes shape.to_svg, "<svg"
    end

    quad = Studio::Geometry.quad_bezier([0, 0], [10, 20], [20, 0], steps: 10)
    assert_equal 11, quad.size
    assert_equal [0.0, 0.0], quad.first
    assert_equal [20.0, 0.0], quad.last

    chained = Studio::Geometry.sample_beziers(
      [0, 0],
      [
        [[5, 10], [15, 10], [20, 0]],
        [[25, -10], [35, -10], [40, 0]]
      ],
      steps: 8
    )
    assert_equal 17, chained.size
    assert_equal [40, 0], chained.last

    mid = Studio::Geometry.sample_polyline([[0, 0], [10, 0], [10, 10]], 0.5)
    assert_equal [10.0, 0.0], mid
    assert_equal [0.0, 0.0], Studio::Geometry.sample_polyline([[0, 0], [10, 0]], -1.0)

    ribbon = Studio::Geometry.tapered_ribbon([[0, 0], [0, 0], [0, -10], [0, -20]], start_hw: 3.0, end_hw: 1.0)
    assert_equal 8, ribbon.size
    assert_raises(ArgumentError) { Studio::Geometry.tapered_ribbon([[0, 0]], start_hw: 2.0, end_hw: 1.0) }

    capped = Studio::Geometry.tapered_ribbon([[0, 0], [0, -20]], start_hw: 4.0, end_hw: 2.0, caps: :both, cap_steps: 4)
    assert_equal 10, capped.size
    assert_in_delta(-22.0, capped.map(&:last).min, 1e-6)
    assert_in_delta 4.0, capped.map(&:last).max, 1e-6
    assert_raises(ArgumentError) { Studio::Geometry.tapered_ribbon([[0, 0], [0, -10]], start_hw: 2.0, end_hw: 1.0, caps: :bad) }

    assert_in_delta Math::PI / 2.0, Studio::Geometry.deg_to_rad(90.0), 1e-9
    px, py = Studio::Geometry.polar_point(10.0, 90.0, origin: [5.0, -3.0])
    assert_in_delta 5.0, px, 1e-9
    assert_in_delta 7.0, py, 1e-9

    rx, ry = Studio::Geometry.rotate_point([12.0, 5.0], 90.0, pivot: [2.0, 5.0])
    assert_in_delta 2.0, rx, 1e-9
    assert_in_delta 15.0, ry, 1e-9
    rotated = Studio::Geometry.rotate_points([[10.0, 0.0], [0.0, 10.0]], 90.0)
    assert_in_delta 0.0, rotated[0][0], 1e-9
    assert_in_delta 10.0, rotated[0][1], 1e-9
    assert_in_delta(-10.0, rotated[1][0], 1e-9)

    arc = Studio::Geometry.arc_points(10.0, 5.0, center: [2.0, 3.0], start_deg: 0.0, end_deg: 180.0, steps: 4)
    assert_equal 5, arc.size
    assert_in_delta 12.0, arc.first[0], 1e-9
    assert_in_delta 2.0, arc[2][0], 1e-9
    assert_in_delta 8.0, arc[2][1], 1e-9

    ring = Studio::Geometry.ellipse_points(10.0, 6.0, steps: 12)
    assert_equal 12, ring.size
    assert_operator Math.hypot(ring.first[0] - ring.last[0], ring.first[1] - ring.last[1]), :>, 1.0

    pt = Studio::Geometry.cubic_point([0, 0], [0, 10], [10, 10], [10, 0], 0.5)
    tan = Studio::Geometry.cubic_tangent([0, 0], [0, 10], [10, 10], [10, 0], 0.5)
    assert_in_delta 5.0, pt[0], 1e-9
    assert_in_delta 7.5, pt[1], 1e-9
    assert_in_delta 15.0, tan[0], 1e-9
    assert_in_delta 0.0, tan[1], 1e-9

    capsule = Studio::Geometry.tapered_capsule([0, 0], [40, 0], 8.0, 4.0)
    assert_kind_of Asobi::Art, capsule
    assert_includes capsule.to_svg, "<circle"
    collapsed_cap = Studio::Geometry.tapered_capsule([5, 5], [5, 5], 6.0, 3.0)
    assert_kind_of Asobi::Art, collapsed_cap

    cmds = [[:M, 0, 0], [:L, 10, 0], [:Q, 15, 5, 10, 10], [:C, 5, 12, 2, 8, 0, 0], [:Z]]
    sampled_cmds = Studio::Geometry.sample_path_commands(cmds, steps: 4)
    assert_equal 10, sampled_cmds.size
    assert_equal [0.0, 0.0], sampled_cmds.first
    assert_equal [0.0, 0.0], sampled_cmds.last

    moon = Studio::Geometry.crescent_moon(34.0)
    assert_instance_of Asobi::Path, moon
    moon_box = moon.box(Asobi::IDENTITY)
    assert_in_delta 34.0, moon_box.height, 0.2
    assert_in_delta 0.0, moon_box.cx, 0.2
    assert_in_delta 0.0, moon_box.cy, 0.2

    cloud = Studio::Geometry.cloud(44.0)
    assert_instance_of Asobi::Path, cloud
    cloud_box = cloud.box(Asobi::IDENTITY)
    assert_in_delta 44.0, cloud_box.width, 0.2
    assert_in_delta 0.0, cloud_box.cx, 0.2
    assert_in_delta 0.0, cloud_box.cy, 0.2

    # rotate_around pivots an Asobi::Art around an arbitrary world point.
    pivoted = Studio::Geometry.rotate_around(Asobi.circle(2).move(right: 10, down: 5), 90.0, [2.0, 5.0])
    piv_box = pivoted.box(Asobi::IDENTITY)
    assert_in_delta 2.0, piv_box.cx, 1e-6
    assert_in_delta 13.0, piv_box.cy, 1e-6

    # Two-bone FK & analytic IK.
    fk_s, fk_e, fk_w = Studio::Geometry.fk_two_bone([10, 20], 30, 0, 20, 90)
    assert_equal [10.0, 20.0], fk_s
    assert_in_delta 40.0, fk_e[0], 1e-9
    assert_in_delta 20.0, fk_e[1], 1e-9
    assert_in_delta 40.0, fk_w[0], 1e-9
    assert_in_delta 40.0, fk_w[1], 1e-9

    ik_s, ik_e, ik_w = Studio::Geometry.ik_two_bone([0, 0], [30, 10], 20, 20, bend_sign: 1.0)
    assert_equal [0.0, 0.0], ik_s
    assert_in_delta 20.0, Math.hypot(ik_e[0] - ik_s[0], ik_e[1] - ik_s[1]), 1e-9
    assert_in_delta 20.0, Math.hypot(ik_w[0] - ik_e[0], ik_w[1] - ik_e[1]), 1e-9
    assert_in_delta 30.0, ik_w[0], 1e-6
    assert_in_delta 10.0, ik_w[1], 1e-6

    # Clamped out-of-reach & zero-distance targets must not produce NaNs.
    _, far_e, far_w = Studio::Geometry.ik_two_bone([0, 0], [100, 0], 10, 15, bend_sign: -1.0)
    assert_in_delta 25.0, far_w[0], 1e-3
    assert far_e[0].finite? && far_e[1].finite?
    _, zero_e, zero_w = Studio::Geometry.ik_two_bone([5, 5], [5, 5], 12, 8)
    assert_in_delta 12.0, Math.hypot(zero_e[0] - 5.0, zero_e[1] - 5.0), 1e-9
    assert_in_delta 8.0, Math.hypot(zero_w[0] - zero_e[0], zero_w[1] - zero_e[1]), 1e-9
    assert_raises(ArgumentError) { Studio::Geometry.ik_two_bone([0, 0], [10, 0], 0, 10) }

    # Deterministic jitter_points & stateless boil_points.
    base_pts = [[0, 0], [10, 10]]
    j1 = Studio::Geometry.jitter_points(base_pts, rng: ::Random.new(7), amp: 1.5)
    j2 = Studio::Geometry.jitter_points(base_pts, rng: ::Random.new(7), amp: 1.5)
    assert_equal j1, j2
    assert(j1.zip(base_pts).all? { |(jx, jy), (bx, by)| (jx - bx).abs <= 1.5 && (jy - by).abs <= 1.5 })

    b0 = Studio::Geometry.boil_points(base_pts, state: 0, id: 3, amp: 0.4)
    b1 = Studio::Geometry.boil_points(base_pts, state: 1, id: 3, amp: 0.4)
    b0_again = Studio::Geometry.boil_points(base_pts, state: 0, id: 3, amp: 0.4)
    assert_equal b0, b0_again
    refute_equal b0, b1
    assert(b0.zip(base_pts).all? { |(jx, jy), (bx, by)| (jx - bx).abs <= 0.4 && (jy - by).abs <= 0.4 })
  end

  def test_pixel_grid_drawing_blitting_and_rle_to_art
    grid = Studio::PixelGrid.new(8, 6, pixel_size: 4, background: "#000000")
    assert_equal [-16.0, -12.0], grid.origin

    grid.hline(1, 4, 0, "#ff0000")
    grid.vline(2, 1, 3, "#00ff00")
    grid.fill_rect(5, 2, 2, 2, "#0000ff")
    grid.px(99, 99, "#ffffff") # out of bounds ignored
    assert_nil grid[99, 99]
    assert_equal "#ff0000", grid[1, 0]
    assert_equal "#00ff00", grid[2, 2]
    assert_equal "#0000ff", grid[6, 3]

    # Reversed endpoints work seamlessly.
    grid.hline(4, 2, 5, "#ff0000")
    assert_equal "#ff0000", grid[3, 5]

    grid.blit(["W.W", " W "], x: 0, y: 1, palette: { "W" => "#ffffff" })
    assert_equal "#ffffff", grid[0, 1]
    assert_equal "#000000", grid[1, 1]
    assert_equal "#ffffff", grid[2, 1]
    assert_equal "#ffffff", grid[1, 2]

    art = grid.to_art
    svg = art.to_svg
    # One compound <path> per non-bg color (#ff0000, #00ff00, #0000ff, #ffffff).
    assert_equal 4, svg.scan("<path").size
    refute_includes svg, 'fill="#000000"'

    # Including bg color emits all 5 layers.
    assert_equal 5, grid.to_art(skip: nil).to_svg.scan("<path").size

    # Empty grid (all bg) produces Asobi.nothing.
    empty = Studio::PixelGrid.new(4, 4, background: "#111111")
    assert_equal Asobi.nothing.to_svg, empty.to_art.to_svg
    assert_raises(ArgumentError) { Studio::PixelGrid.new(0, 4) }
    assert_raises(ArgumentError) { Studio::PixelGrid.new(4, 4, pixel_size: 0) }
  end

  def test_layout_and_stage_scene_shortcuts
    assert_equal [], Studio::Layout.positions(0, 100)
    assert_equal [0.0], Studio::Layout.positions(1, 100)
    assert_equal [-50.0, 0.0, 50.0], Studio::Layout.positions(3, 100)

    pts = Studio::Layout.grid(cols: 3, rows: 2, width: 100, height: 60, margin_x: 10, margin_y: 10)
    assert pts.frozen?
    assert_equal 6, pts.size
    assert_equal(-40.0, pts.first.x)
    assert_equal(-20.0, pts.first.y)
    assert_equal(40.0, pts.last.x)
    assert_equal(20.0, pts.last.y)
    assert_in_delta 1.0, pts.last.col_norm, 1e-9
    assert_in_delta 1.0, pts.last.row_norm, 1e-9

    rng1 = ::Random.new(42)
    rng2 = ::Random.new(42)
    s1 = Studio::Layout.stratified_grid(cols: 4, rows: 3, width: 200, height: 120, rng: rng1, fill: 0.8)
    s2 = Studio::Layout.stratified_grid(cols: 4, rows: 3, width: 200, height: 120, rng: rng2, fill: 0.8)
    assert_equal s1, s2
    assert(s1.all? { |pt| pt.x.between?(-100.0, 100.0) && pt.y.between?(-60.0, 60.0) })

    sampled = Studio::Layout.min_distance_sample(pts, count: 4, min_dist: 39.0, rng: ::Random.new(7))
    assert_operator sampled.size, :<=, 4
    sampled.combination(2) do |a, b|
      assert_operator Math.hypot(a.x - b.x, a.y - b.y), :>=, 39.0
    end

    stage = Studio::Stage.new(preset: :square, seed: 11)
    stage_grid = stage.grid(cols: 3, rows: 3, margin_x: 30, margin_y: 30)
    assert_equal(-150.0, stage_grid.first.x)
    assert_equal stage.stratified_grid(cols: 3, rows: 3, key: :stars),
                 stage.stratified_grid(cols: 3, rows: 3, key: :stars)

    seq_stage = Studio::Sequence::Stage.new(preset: :square, seed: 11)
    scene = LayoutTestScene.new(seq_stage)
    assert_equal 9, scene.grid(cols: 3, rows: 3).size
    assert_equal scene.stratified_grid(cols: 3, rows: 3, key: :pollen),
                 scene.stratified_grid(cols: 3, rows: 3, key: :pollen)
  end

  def test_sequence_frame_renderer_hashes_all_shared_studio_primitives
    seq = Studio::Sequence.new(slug: "cache-test", preset: :square)
    files = Studio::Sequence::FrameRenderer.source_files_for(seq)
    rel_paths = files.map { |path| path.sub("#{Studio::ROOT}/", "") }

    %w[
      lib/studio.rb
      lib/studio/color.rb
      lib/studio/ease.rb
      lib/studio/geometry.rb
      lib/studio/layout.rb
      lib/studio/pixel_grid.rb
      lib/studio/voxel.rb
      lib/studio/voxel/camera.rb
      lib/studio/voxel/face_projector.rb
      lib/studio/voxel/scene.rb
      lib/studio/palettes.rb
      lib/studio/stage.rb
    ].each do |expected|
      assert_includes rel_paths, expected
    end
  end
end
