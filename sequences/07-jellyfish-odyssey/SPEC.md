# 07 — Jellyfish Odyssey

- **Slug**: `07-jellyfish-odyssey`
- **Collections**: Ocean
- **Preset**: `:reel` (`[270, 480]` -> `1080×1920`, `30` fps)
- **Canvas / Paper**: `[270, 480]`
- **FPS**: `30`
- **Duration**: `21.0s` (`630` frames, `loop: true`)
- **Poster**: `{ scene: :ribbon_school, t: 0.45 }`
- **Created**: 2026-12-11
- **Status**: Active

## Concept

Expanding the solitary hand-drawn jellyfish of `26-jellyfish-drift` into a crisp 21-second circular ocean odyssey, a single unbroken glowing protagonist drifts out of its quiet plum-indigo sanctuary and rides shifting currents across five floorless underwater biomes. As the virtual camera pulls smoothly back from an intimate close-up to vast oceanic scale, the jellyfish weaves through a dense swaying kelp cathedral, parts a streaming ribbon of schooling fish while a colossal humpback whale glides through the deep distance, climbs vertically into sunlit surface caustics and slanted pale-lime beams, and rides a cool descending eddy past a pulsing bloom of fellow bioluminescent jellies before zooming seamlessly home to the opening frame.

## Stage & Visual Direction

- **Sequence Archetype**: `shared-world` — anchored by `JellyfishOdyssey::OceanWorld` (`ocean_world.rb`, placed outside `scenes/`), which provides the unified articulated `HeroJellyfish` rig, double-pass dry-marker boil renderer, two-layer backdrop/foreground scene hooks (`render_backdrop` + `render_foreground`), kelp/fish/whale/companion-jelly builders, and wrapping plankton/bubble particles so the hero never dissolves, snaps, or breaks its 10 fps outline boil across chapter handoffs.
- **Stage & Safe Zones**: `preset: :reel` (`[270, 480]` × `scale: 4` -> `1080×1920`), `fps: 30`, `grain: 0.03`, `seed: 4207`, `loop: true`. Coordinates are centered (`x ∈ [-135, 135]`, `y ∈ [-240, 240]`, positive `y` pointing down). Instagram Reel safe-zone margins are respected for the hero jellyfish and primary focal subjects across all five acts (`x ∈ [-92, 92]`, `y ∈ [-170, 140]`). Strictly no ocean floor, horizon line, or seabed appears in any scene.
- **2D Dimensionality & Silhouettes**:
  - **Hero Signature (Line-and-Fill Dry Marker)**: Preserves the tactile hand-drawn look of `26-jellyfish-drift` — translucent seafoam bell wash, underside shadow crescent, `#348AA7` inner depth crescent, 4-lobe moon-jelly clover motif, 3 radial ribs, 2 back + 4 hero foreground tentacles, 3 ruffled oral arms, soft `glowing` rim aura, and double-pass boiling dry-marker outlines (compensated so rendered stroke width stays `>= 1.25` px at `0.42×` wide ocean scale).
  - **World & Secondary Creatures (Lineless Silhouettes)**: Boiling dry-marker outlines are reserved exclusively as the hero jellyfish's signature (with subtle secondary `#348AA7` edge strokes on close sanctuary kelp). Schooling fish, deep-layer kelp canopies, surface caustic ribbons, sunbeams, companion twilight jellies, and the giant blurred `#525174` humpback whale are pure flat 2D lineless silhouettes layered by opacity and `blurred` depth separation.
  - **3-Frame "Boil" Continuity (10 fps)**: A deterministic 6-state jitter table (`BOIL_STATES = 6`) steps every 3 frames. Both `90`-frame scenes (`30` boil steps = `5 × 6`) and `36`-frame bridges (`12` boil steps = `2 × 6`) complete exact integer boil cycles, guaranteeing zero boil jumps across any seam or the 21-second loop wrap.
- **Color Script & Palettes**: Core 5-hex palette across deep-water acts (`:sanctuary`, `:kelp_cathedral`, `:twilight_bloom`), loosened with subtle lighter tints via `Studio::Color.tint` in `:ribbon_school` and `:sunbreak` so the hero's bell, linework, and sunlit caustics pop crisply against bright `#348AA7` open water:
  - `#513B56` — Deep plum-indigo (`:sanctuary` ground, deepest kelp silhouettes, hero underside shadow, twilight depth veil).
  - `#525174` — Muted slate-indigo (`:kelp_cathedral` and `:twilight_bloom` grounds, far kelp, giant blurred humpback whale, deep-layer fish).
  - `#348AA7` — Playful ocean teal (`:ribbon_school` and `:sunbreak` grounds, mid-depth kelp, hero inner bell crescent and oral arms; lightly tinted via `Studio::Color.tint("#348AA7", 0.22)` for upper-surface glow).
  - `#5DD39E` — Seafoam green (hero bell wash, secondary tentacles, near schooling fish, surface caustics; tinted `+28%` in sunlit open-sea chapters).
  - `#BCE784` — Spring lime (hero dry-marker outlines, bioluminescent glow rim & 4-lobe clover, sunbeams, plankton/bubbles; tinted `+38%..+52%` in `:ribbon_school` and `:sunbreak`).
- **Typography**: None (pure wordless visual odyssey).

## Scenes & Transitions

### Timeline Summary

| # | Segment | Class / Bridge | Duration | Loops | Frames (30 fps) | Background Hex |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | Scene `:sanctuary` | `JellyfishOdyssey::SanctuaryScene` | `3.0s` | `1` | `90` | `#513B56` |
| 2 | Transition | `JellyfishOdyssey::CurrentBridge` (`:pan_right`, `1.0× -> 0.65×`) | `1.2s` | `-` | `36` | `#513B56 -> #525174` (OKLab) |
| 3 | Scene `:kelp_cathedral` | `JellyfishOdyssey::KelpCathedralScene` | `3.0s` | `1` | `90` | `#525174` |
| 4 | Transition | `JellyfishOdyssey::CurrentBridge` (`:pan_right`, `0.65× -> 0.42×`) | `1.2s` | `-` | `36` | `#525174 -> #348AA7` (OKLab) |
| 5 | Scene `:ribbon_school` | `JellyfishOdyssey::RibbonSchoolScene` | `3.0s` | `1` | `90` | `#348AA7` |
| 6 | Transition | `JellyfishOdyssey::CurrentBridge` (`:climb_up`, `0.42× -> 0.50×`) | `1.2s` | `-` | `36` | `#348AA7` |
| 7 | Scene `:sunbreak` | `JellyfishOdyssey::SunbreakScene` | `3.0s` | `1` | `90` | `#348AA7` |
| 8 | Transition | `JellyfishOdyssey::CurrentBridge` (`:descend_down`, `0.50× -> 0.58×`) | `1.2s` | `-` | `36` | `#348AA7 -> #525174` (OKLab) |
| 9 | Scene `:twilight_bloom` | `JellyfishOdyssey::TwilightBloomScene` | `3.0s` | `1` | `90` | `#525174` |
| 10 | Closing Transition | `JellyfishOdyssey::CurrentBridge` (`:zoom_home`, `0.58× -> 1.0×`) | `1.2s` | `-` | `36` | `#525174 -> #513B56` (OKLab) |

## Export Targets

- [x] Chunked HTML timeline preview (`bin/preview-sequence 07-jellyfish-odyssey --no-open`)
- [x] Gallery player & poster SVG (`bin/export 07-jellyfish-odyssey` -> `player.html`, `preview.svg`)
- [ ] Deterministic `1080×1920` MP4 render (`bin/render-sequence 07-jellyfish-odyssey`)

## Notes & Iterations

- v1: Built `07-jellyfish-odyssey` expanding `26-jellyfish-drift` into a 42.0s / 1260-frame shared-world `Studio::Sequence` with two-layer `CurrentBridge` transitions (`render_backdrop` + `render_foreground`), exact 10 fps boil alignment across 180-frame scenes and 72-frame bridges, and lighter `Studio::Color.tint` accents + zoom-compensated dry-marker outlines in `:ribbon_school` and `:sunbreak`.
- v2: Halved total runtime to `21.0s` (`630` frames: `3.0s` / `90`-frame scenes and `1.2s` / `36`-frame bridges) while keeping all 5 scenes, re-aligned `BOIL_STATES = 6` for exact 10 fps seam-free boil cycles, and adjusted internal pulse/swim/bubble cycle counts to preserve natural real-world motion speed.
- v3: Reversed the `:ribbon_school` humpback whale to swim right-to-left (`facing: :left`, `scale: 0.92`) from fully off-frame right (`x = +265`) to fully off-frame left (`x = -265`), and omitted it during `CurrentBridge` pre-roll/post-roll (`in_bridge: true`) so it glides completely off-screen before the transition without jumping back.
