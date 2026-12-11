# 26 — Jellyfish Drift

- **Slug**: `26-jellyfish-drift`
- **Category**: `generative`
- **Created**: 2026-12-11
- **Status**: Active
- **Canvas / Paper**: `[270, 480]`

## Concept

A solitary hand-drawn jellyfish drifts through open, floorless plum-indigo water (`#513B56`), bobbing gently upward in two hypnotic propulsion pulses across a seamless 8-second loop while sparse background kelp ribbons sway slowly from below frame. Rendered with an organic dry-marker line quality and a tactile 3-frame (10 fps) outline boil, the translucent seafoam bell (`#5DD39E`) and trailing tentacles ripple in lively spring-lime strokes (`#BCE784`), cresting in a soft bioluminescent glow swell on the second pulse before settling cleanly back to the seam.

## Visual Direction

- **Aspect Ratio & Framing**: `9:16 Reel` on `[270, 480]` (centered coordinates `x ∈ [-135, 135]`, `y ∈ [-240, 240]`, positive `y` pointing down). Instagram Reel safe-zone margins are observed: top clearance `y >= -170`, bottom clearance `y <= 140`, and right-rail clearance `x <= 92` for focal geometry. The jellyfish bell hovers near `[0, -52]` with trailing tentacles extending to `y ≈ +120`, preserving generous open water above, around, and beneath the subject.
- **Dimensionality & Line Style**: Flat 2D hand-drawn line-and-fill with an organic dry-marker / thick pencil aesthetic simulated in pure SVG:
  - **Double-Pass Dry-Marker Outlines**: Every primary outline is drawn as a main jittered `Studio::Geometry.world_path` stroke (`width: 2.0..2.7`, smooth dense point sampling) layered with a subtly offset, lower-opacity (`0.42`) thinner echo stroke (`width: 1.0..1.4`) to evoke toothy dry-media texture rather than sterile vector lines.
  - **3-Frame "Boil" (10 fps)**: Control points on the jellyfish bell, oral arms, tentacles, kelp edges, and plankton flecks step through an 8-state deterministic jitter table every 3 frames (`boil_idx = ((frame / 3) % 8)`), with calm micro-boil (`±0.8..1.1 px` on the bell, `±1.2..1.6 px` on tentacle tips and kelp).
- **Background / Ground**: `"#513B56"` (deep plum-indigo open water; strictly no ocean floor, horizon line, or seabed).
- **Palette**: Custom spring-underwater palette with explicit layer roles:
  - `#513B56` — Open water background ground.
  - `#525174` — Farthest muted background kelp silhouettes, subtle upper ambient wash, and inner-bell under-shadow.
  - `#348AA7` — Mid-depth swaying kelp ribbons, translucent bell depth crescent, and inner frilly oral arms.
  - `#5DD39E` — Translucent jellyfish dome fill (`opacity: 0.48..0.54`), radial bell ribs, and secondary trailing tentacles.
  - `#BCE784` — Hero dry-marker boiling outlines on bell and outer tentacles, bioluminescent glow-swell rim, subtle 4-lobe inner moon-jelly clover motif, and bright rising plankton flecks.
- **Effects & Texture**: Subtle `glowing` halo on the `#BCE784` bell rim and inner luminescence core (modulated gently during the second pulse), soft `blurred` wash on the deepest `#525174` kelp layer for underwater depth separation, `opacity` layering on translucent washes, and canvas-wide `grain: true` for tactile paper/dry-marker grit.
- **Typography**: None.

## Motion / Object-to-Art Design

- **Focal Point & Hero Moment**: The centered jellyfish bell and its 6 lagging trailing tentacles (2 back + 4 hero foreground) form the visual anchor. Across two `4.0s` propulsion pulses, the **hero moment** lands at `t = 0.6875` (`5.5s`) during the crest of the second upward glide, when a subtle `#BCE784` bioluminescent glow swell blooms along the bell dome, 4-lobe inner clover motif, and upper oral arms before receding smoothly into the loop wrap.
- **Loop Duration & Frame Budget**: `8.0s` at `30` fps (`240` frames; well within the `<= 900` frame limit).
- **Loop Seam Strategy**: All continuous motions use integer-harmonic periodic functions of normalized loop progress `t ∈ [0.0, 1.0)` (`1` cycle = `8.0s`, `2` cycles = `4.0s`), all rising plankton flecks wrap modulo exact vertical travel distances (`dy = span`), and the 3-frame boil covers `240 / 3 = 80` boil steps cycling an 8-state pre-seeded jitter table (`80 % 8 == 0`, exactly `10` full boil cycles). Frame `240` matches frame `0` identically in position, velocity, glow intensity, and boil state.
- **Timing & Easing**:
  - **Bell Propulsion & Bobbing (`every: 8`, 2 sub-cycles of `4.0s`)**: Asymmetric organic pulse using a 2-cycle base harmonic blended with a phase-shifted 4-cycle overtone: a crisp contraction narrows bell width by `~10%`, elongates dome height by `~8%`, and flares the scalloped rim, followed by a buoyant upward glide (`Δy = -18` px peak) and languid drift back down (`+18` px trough).
  - **Gentle Lateral Drift (`8.0s`, 1 cycle)**: Subtle horizontal float (`±6` px in `x`) and soft bell tilt (`±3.5°`) across the full 8-second loop so the two pulses feel subtly distinct and alive.
  - **Tentacle & Oral-Arm Wave Lag (`4.0s` traveling wave)**: Each tentacle spine samples `16` points whose horizontal displacement follows a traveling sine wave `A(s) * sin(2π * (2t - 0.65 * s) + φ_i)` increasing in amplitude toward the tip (`s ∈ [0, 1]`), producing fluid underwater drag behind the bell.
  - **Background Kelp Sway (`8.0s`, 1 cycle)**: 4 slender kelp ribbons anchored off-screen at `y = 265` sway out of phase (`φ_k` staggered across `0..2π`), with minimal movement near the bottom frame edge and languid `±15..20` px lateral sweeps toward their upper tips.
  - **Bioluminescent Glow Swell (`8.0s`, 1 beat)**: Smooth `Studio::Ease.periodic_pulse` raised-cosine envelope centered at `t = 0.6875` (`5.5s`, rise `0.16`, fall `0.18`) boosting the bell rim's `#BCE784` glow opacity from `0.22` to `0.58`, inner clover motif from `0.18` to `0.48`, and brightening inner bell ribs.
  - **Rising Plankton Flecks (`8.0s` modulo wrap)**: 12 tiny boiling specks (`r = 1.0..2.2` px) drifting steadily upward (`1` full canvas wrap per `8.0s`) with gentle `±3..5.5` px horizontal wobble.

## Interactivity & Audio

- **Interactivity**: None (`Category: generative`).
- **Audio & Sound**: None.

## Export Targets

- [x] Standalone HTML (`exports/26-jellyfish-drift/26-jellyfish-drift.html`)
- [x] Static SVG at rest (`exports/26-jellyfish-drift/26-jellyfish-drift.svg`)
- [x] Hero keyframe SVG (`bin/export 26-jellyfish-drift --at 5.5`)
- [ ] Optional MP4 / GIF loop (`bin/render-loop 26-jellyfish-drift`)

## Build Plan & Verification

### Layer Stack (Back to Front)

1. **Background**: Solid `"#513B56"` open-water ground with a subtle vertical depth hint via a soft, very low-opacity (`0.12`) `#525174` upper-mid ambient elliptical wash (no floor, no hard horizon).
2. **Midground (Sparse Waving Kelp)**: 4 tall, slender kelp ribbons rooted off-screen below (`y = 265`) along the outer margins (`x = -112, -74, 82, 116`) reaching heights between `y = -115` and `y = -15`:
   - Far pair (`x = -112, 116`): `#525174` translucent tapered ribbons (`opacity: 0.48`), subtly `blurred(1.2)` with sparse ruffled leaf blades.
   - Near pair (`x = -74, 82`): `#348AA7` translucent ribbons (`opacity: 0.42`) paired with a faint boiling `#348AA7` dry-marker center/edge stroke (`opacity: 0.55`).
3. **Hero Subject (Bobbing Jellyfish)**: Centered near `[0, -52]`, animated as a unified articulated rig:
   - **Back Tentacles & Inner Oral Arms**: 2 far slender tentacles (`#348AA7` / `#5DD39E`, `opacity: 0.55`) and 3 wider ruffled oral arms (`#348AA7` translucent fill + boiling `#5DD39E` edge stroke) hanging beneath the bell skirt.
   - **Translucent Dome Bell**: Rounded umbrella dome (`width ≈ 96`, `height ≈ 54` at rest) with scalloped underside margin, layered from back to front: soft `#525174` underside shadow crescent (`opacity: 0.40`), translucent `#5DD39E` main body wash (`opacity: 0.48..0.54`), curved `#348AA7` inner depth crescent (`opacity: 0.32`), subtle 4-lobe `#BCE784` moon-jelly clover motif (`opacity: 0.18..0.48`), and 3 delicate `#BCE784` internal radial ribs (`opacity: 0.35..0.65`).
   - **Bioluminescent Glow Halo**: Soft `#BCE784` `glowing` bell-rim aura whose opacity swells cleanly at `t = 0.6875` (`5.5s`).
   - **Dry-Marker Boiling Outlines**: Double-pass `#BCE784` jittered outline around the bell dome, scalloped hem, and 4 foreground trailing tentacles.
4. **Foreground / Framing**: 12 sparse, hand-drawn boiling plankton/bubble flecks (`#BCE784` and `#5DD39E`, `opacity: 0.28..0.68`) drifting gently upward in the open water around the jellyfish.

### Ruby Structure & Primitives

- **Requires & Helpers**: `# frozen_string_literal: true`, `require_relative "../../lib/studio"`, using `Studio.compose`, `Studio::Ease` (`TAU`, `lerp`, `periodic_pulse`), and `Studio::Geometry` (`world_path`, `tapered_ribbon`).
- **Deterministic Seed**: `SEED = 4207` via `::Random.new(SEED)` pre-generating the 8-state boil jitter table and plankton flecks.
- **Ending `show` Call**: `show scene, on: JellyfishDrift::BG, paper: [270, 480], grain: true`.

### Verification & QA Checkpoints

- **Lint**: `bin/rubocop sketches/26-jellyfish-drift/sketch.rb` exits `0`.
- **Hero Keyframe(s)**: `bundle exec bin/export 26-jellyfish-drift --at 5.5 --force` (run BEFORE primary export).
- **Primary Export**: `bundle exec bin/export 26-jellyfish-drift --force` (run LAST so `.export-meta.json`, `.svg`, and `.html` stay current).

## Notes & Iterations

- v1 (2026-12-11): Initial implementation with 8-second (240-frame) seamless propulsion loop, 10 fps 8-state dry-marker boil, double-pass outlines, 4 swaying kelp ribbons, 4-lobe bioluminescent inner moon-jelly clover motif peaking at 5.5s, and 12 wrapping plankton flecks.
