# frozen_string_literal: true

# Unit tests for `Studio::Voxel` (Camera, FaceProjector, Scene, exact AABB topological sort,
# unit grid culling, variable-size solids, decals, billboards, pixel-art extrusion, and single-path strokes).
# Run with: `bundle exec rake test` (or `ruby test/voxel_test.rb`).

require "minitest/autorun"
require_relative "../lib/studio"

class VoxelTest < Minitest::Test
  def test_camera_orthographic_and_perspective_projection
    ortho = Studio::Voxel.camera(pitch: 24.0, yaw: 35.0, scale: 14.0, origin: [10.0, 20.0])
    origin_pt = ortho.project(0.0, 0.0, 0.0)
    assert_in_delta 10.0, origin_pt[0], 1e-9
    assert_in_delta 20.0, origin_pt[1], 1e-9

    assert_operator ortho.depth(0.0, 0.0, 3.0), :>, ortho.depth(0.0, 0.0, -3.0)
    assert_operator ortho.depth(0.0, 3.0, 0.0), :>, ortho.depth(0.0, -3.0, 0.0)

    persp = Studio::Voxel.camera(pitch: 24.0, yaw: 35.0, scale: 14.0, origin: [10.0, 20.0], perspective: 20.0)
    near_ortho = ortho.project(2.0, 0.0, 2.0)
    near_persp = persp.project(2.0, 0.0, 2.0)
    far_ortho = ortho.project(-2.0, 0.0, -2.0)
    far_persp = persp.project(-2.0, 0.0, -2.0)

    near_dist_ortho = Math.hypot(near_ortho[0] - 10.0, near_ortho[1] - 20.0)
    near_dist_persp = Math.hypot(near_persp[0] - 10.0, near_persp[1] - 20.0)
    far_dist_ortho = Math.hypot(far_ortho[0] - 10.0, far_ortho[1] - 20.0)
    far_dist_persp = Math.hypot(far_persp[0] - 10.0, far_persp[1] - 20.0)
    assert_operator near_dist_persp, :>, near_dist_ortho
    assert_operator far_dist_persp, :<, far_dist_ortho

    # Backface culling across all four yaw quadrants.
    cam_q1 = Studio::Voxel.camera(pitch: 25.0, yaw: 35.0)
    assert cam_q1.facing?(0.0, 0.0, 1.0)
    assert cam_q1.facing?(1.0, 0.0, 0.0)
    refute cam_q1.facing?(0.0, 0.0, -1.0)
    refute cam_q1.facing?(-1.0, 0.0, 0.0)

    cam_q2 = Studio::Voxel.camera(pitch: 25.0, yaw: 135.0)
    assert cam_q2.facing?(1.0, 0.0, 0.0)
    assert cam_q2.facing?(0.0, 0.0, -1.0)
    refute cam_q2.facing?(0.0, 0.0, 1.0)

    cam_q3 = Studio::Voxel.camera(pitch: 25.0, yaw: 225.0)
    assert cam_q3.facing?(-1.0, 0.0, 0.0)
    assert cam_q3.facing?(0.0, 0.0, -1.0)
    refute cam_q3.facing?(1.0, 0.0, 0.0)

    cam_q4 = Studio::Voxel.camera(pitch: 25.0, yaw: 315.0)
    assert cam_q4.facing?(-1.0, 0.0, 0.0)
    assert cam_q4.facing?(0.0, 0.0, 1.0)
    refute cam_q4.facing?(1.0, 0.0, 0.0)

    gquad = ortho.ground_quad(0.0, 0.0, width: 4.0, depth: 4.0, ground_y: 0.0)
    assert_equal 4, gquad.length
  end

  def test_tones_and_color_ramp_interop
    tones = Studio::Voxel.tones("#588157")
    assert_equal %i[top lit shade], tones.keys
    assert_equal "#588157", tones[:lit]
    refute_equal tones[:top], tones[:lit]
    refute_equal tones[:shade], tones[:lit]

    assert_equal tones, Studio::Voxel.normalize_palette("#588157")

    custom = { top: "#aaaaaa", lit: "#666666", shade: "#222222" }
    assert_same custom, Studio::Voxel.normalize_palette(custom)

    ramp = Studio::Color.ramp("#588157")
    mapped = Studio::Voxel.normalize_palette(ramp)
    assert_equal ramp[:rim], mapped[:top]
    assert_equal ramp[:base], mapped[:lit]
    assert_equal ramp[:shade], mapped[:shade]
    assert_equal ramp[:deep], mapped[:bottom]

    cam = Studio::Voxel.camera(pitch: 25.0, yaw: 35.0)
    assert_equal "#aaaaaa", cam.shade_color(custom, 0.0, 1.0, 0.0)
    assert_equal "#222222", cam.shade_color(custom, 0.0, -1.0, 0.0)
    slope_color = cam.shade_color(custom, 0.0, 0.707, 0.707)
    assert_match(/\A#[0-9a-f]{6}\z/i, slope_color)

    assert_raises(ArgumentError) { Studio::Voxel.normalize_palette({ only: "#fff" }) }
    assert_raises(ArgumentError) { Studio::Voxel.normalize_palette(123) }
  end

  def test_unit_grid_occlusion_and_single_path_stroke
    cam = Studio::Voxel.camera(pitch: 25.0, yaw: 35.0, scale: 16.0)

    scene = Studio::Voxel.scene(stroke: :self, stroke_width: 0.4) do |sc|
      sc.set(0, 0, 0, color: "#439964")
      sc.voxel(1, 0, 0, color: "#2ec4b6")
    end

    svg = scene.render(cam, sort: :auto).to_svg
    # 2 adjacent cubes share 1 interior face (+X of cube 0 / -X of cube 1):
    # cube 0 shows top + front (2 faces); cube 1 shows top + front + right (3 faces) => 5 total.
    assert_equal 5, svg.scan("<path ").length
    assert_equal 5, svg.scan(/fill="#[0-9a-f]{6}"/i).length
    assert_equal 5, svg.scan(/stroke="#[0-9a-f]{6}"/i).length
  end

  def test_aabb_topological_sort_wide_slab_vs_corner_pebble
    cam = Studio::Voxel.camera(pitch: 24.0, yaw: 35.0, scale: 18.0)
    slab_color = { top: "#112233", lit: "#112233", shade: "#112233" }
    pebble_color = { top: "#ee4455", lit: "#ee4455", shade: "#ee4455" }

    # The pebble sits on the far corner [-2.5, 1.0, -2.5], so its centroid depth is strictly
    # farther behind the camera than the wide soil slab centered at [0.0, 0.5, 0.0].
    assert_operator cam.depth(-2.5, 1.2, -2.5), :<, cam.depth(0.0, 0.5, 0.0)

    scene = Studio::Voxel.scene(stroke: :none) do |sc|
      # Deliberately add pebble FIRST so insertion order would also fail without AABB sorting.
      sc.box(-2.5, 1.0, -2.5, width: 0.5, height: 0.4, depth: 0.5, color: pebble_color, anchor: :bottom)
      sc.slab(0.0, 0.0, 0.0, width: 6.0, depth: 6.0, height: 1.0, color: slab_color, anchor: :bottom)
    end

    svg = scene.render(cam, sort: :aabb).to_svg
    slab_pos = svg.index("#112233")
    pebble_pos = svg.index("#ee4455")
    refute_nil slab_pos
    refute_nil pebble_pos
    assert_operator slab_pos, :<, pebble_pos, "Wide slab must be drawn before pebble resting on its far corner"
  end

  def test_aabb_sort_front_wall_occludes_interior_box
    cam = Studio::Voxel.camera(pitch: 24.0, yaw: 35.0, scale: 18.0)
    interior_color = { top: "#22cc88", lit: "#22cc88", shade: "#22cc88" }
    wall_color = { top: "#cc7733", lit: "#cc7733", shade: "#cc7733" }

    scene = Studio::Voxel.scene(stroke: :none) do |sc|
      sc.slab(0.0, 0.0, 2.8, width: 5.0, depth: 0.5, height: 1.5, color: wall_color, anchor: :bottom)
      sc.box(0.0, 0.5, 0.0, width: 1.8, height: 2.5, depth: 1.8, color: interior_color, anchor: :bottom)
    end

    svg = scene.render(cam, sort: :aabb).to_svg
    assert_operator svg.index("#22cc88"), :<, svg.index("#cc7733")
  end

  def test_variable_size_solids_wedge_and_prism
    cam = Studio::Voxel.camera(pitch: 24.0, yaw: 35.0, scale: 16.0)
    scene = Studio::Voxel.scene(stroke: "#2b2d42", stroke_width: 0.8)

    %i[pos_z neg_z pos_x neg_x].each_with_index do |facing, idx|
      scene.wedge(idx * 2.0 - 3.0, 0.0, 0.0, width: 1.2, height: 1.4, depth: 1.2, facing:, color: "#7fa074")
    end

    scene.pillar(-2.0, 0.0, 2.0, height: 2.2, size: 0.6, color: "#b87d4e")
    scene.prism(2.0, 0.0, 2.0, radius: 0.8, height: 1.5, sides: 6, color: "#f7f4ea")
    scene.prism(0.0, 0.0, 2.5, radius: 0.6, height: 1.2, sides: 8, rotation_deg: 22.5, color: "#dce6c6")

    svg = scene.render(cam).to_svg
    assert_includes svg, "<path "
    assert_includes svg, 'stroke="#2b2d42"'
  end

  def test_face_projector_and_box_decal_and_billboard
    cam = Studio::Voxel.camera(pitch: 24.0, yaw: 35.0, scale: 18.0)
    scene = Studio::Voxel.scene(stroke: "#2b2d42", stroke_width: 0.7)

    front = scene.face_projector(0.0, 1.0, 0.0, width: 2.0, height: 2.0, depth: 2.0,
                                 face: :front, camera: cam, anchor: :bottom, offset: 0.02)
    back = scene.face_projector(0.0, 1.0, 0.0, width: 2.0, height: 2.0, depth: 2.0,
                                face: :back, camera: cam, anchor: :bottom, offset: 0.02)

    assert_instance_of Studio::Voxel::FaceProjector, front
    assert_nil back

    eye_uv = Studio::Geometry.ellipse_points(0.12, 0.16, center: [-0.2, 0.1], steps: 10)
    eye_path = front.polygon(eye_uv, smooth: true, closed: true).colored("#2b2d42")
    assert_includes eye_path.to_svg, "<path "

    scene.box(0.0, 1.0, 0.0, width: 2.0, height: 2.0, depth: 2.0, color: "#f7f4ea", anchor: :bottom)
    scene.box_decal(0.0, 1.0, 0.0, width: 2.0, height: 2.0, depth: 2.0, face: :front,
                    center_u: 0.0, center_v: 0.0, span_u: 0.4, span_v: 0.2,
                    color: "#ff8fa3", anchor: :bottom)
    scene.box_decal(0.0, 1.0, 0.0, width: 2.0, height: 2.0, depth: 2.0, face: :back,
                    color: "#00ff00", anchor: :bottom)
    scene.billboard(0.0, 2.0, 1.05) { |sx, sy| Asobi.circle(3.0).colored("#ffd166").move(right: sx, down: sy) }
    scene.ground_shadow(0.0, 0.0, width: 2.0, depth: 2.0, ground_y: 0.0, color: "#dfd6c3", opacity: 0.6)

    svg = scene.render(cam).to_svg
    assert_includes svg, "#ff8fa3"
    refute_includes svg, "#00ff00"
    assert_includes svg, "#ffd166"
    assert_includes svg, "#dfd6c3"
  end

  def test_pixel_art_extrusion_and_with_offset_and_merge
    cam = Studio::Voxel.camera(pitch: 24.0, yaw: 35.0, scale: 16.0)
    heart_rows = [
      " X X ",
      "XXXXX",
      " XXX ",
      "  X  "
    ]

    base = Studio::Voxel.scene(stroke: :self, stroke_width: 0.3)
    base.slab(0.0, 0.0, 0.0, width: 4.0, depth: 4.0, height: 0.5, color: "#6e503c")

    overlay = Studio::Voxel.scene(stroke: "#2b2d42", stroke_width: 0.5)
    overlay.with_offset(0.0, 1.5, 0.0) do |sc|
      sc.with_offset(0.5, 0.25, 0.0) do |inner|
        inner.pixel_art(
          heart_rows,
          plane: :xy,
          size: 0.25,
          depth: 0.2,
          palette: { "X" => { top: "#ff6b8a", lit: "#ff6b8a", shade: "#ff6b8a" } }
        )
      end
    end

    assert_equal 1, base.items.length
    assert_equal 11, overlay.items.length

    merged = base.merge(overlay)
    assert_equal 1, base.items.length, "merge must not mutate base scene"
    assert_equal 11, overlay.items.length, "merge must not mutate overlay scene"
    assert_equal 12, merged.items.length

    xz_scene = Studio::Voxel.scene(stroke: :none)
    xz_scene.pixel_art(
      ["X.", ".X"],
      plane: :xz,
      size: 0.5,
      depth: 0.3,
      palette: { X: { top: "#ffe27a", lit: "#ffe27a", shade: "#ffe27a" } }
    )
    assert_equal 2, xz_scene.items.length

    svg = merged.render(cam).to_svg
    assert_includes svg, "#ff6b8a"
    assert_includes xz_scene.render(cam).to_svg, "#ffe27a"
  end

  def test_stroke_modes
    cam = Studio::Voxel.camera(pitch: 25.0, yaw: 35.0, scale: 16.0)

    none_svg = Studio::Voxel.scene(stroke: :none) do |sc|
      sc.box(0.0, 0.0, 0.0, color: "#588157")
    end.render(cam).to_svg
    refute_match(/stroke="#[0-9a-f]{6}"/i, none_svg)

    ink_svg = Studio::Voxel.scene(stroke: "#2b2d42", stroke_width: 0.85) do |sc|
      sc.box(0.0, 0.0, 0.0, color: "#588157")
    end.render(cam).to_svg
    assert_includes ink_svg, 'stroke="#2b2d42"'
    assert_includes ink_svg, 'stroke-width="0.85"'

    self_svg = Studio::Voxel.scene(stroke: :self, stroke_width: 0.4) do |sc|
      sc.box(0.0, 0.0, 0.0, color: { top: "#11aa44", lit: "#228833", shade: "#005522" })
    end.render(cam).to_svg
    assert_includes self_svg, 'fill="#11aa44" stroke="#11aa44" stroke-width="0.4"'

    expected_tinted = Studio::Color.shade("#005522", 0.24, target: "#3b3230")
    tinted_svg = Studio::Voxel.scene(stroke: :tinted, stroke_width: 0.55) do |sc|
      sc.box(0.0, 0.0, 0.0, color: { top: "#11aa44", lit: "#228833", shade: "#005522" })
    end.render(cam).to_svg
    assert_includes tinted_svg, %(stroke="#{expected_tinted}")
    assert_includes tinted_svg, 'stroke-width="0.55"'
    refute_includes tinted_svg, 'stroke="#11aa44"'
    refute_includes tinted_svg, 'stroke="#2b2d42"'
  end
end
