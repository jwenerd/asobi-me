# 98 — Naturalist Santa Capybara

- **Slug**: `98-naturalist-santa-capybara`
- **Collections**: Deadpan Santa Rodents, Botanical
- **Created**: 2026-12-19
- **Status**: Active
- **Canvas / Paper**: `[360, 360]`

## Concept
An 1800s explorer-naturalist field sketch of a deadpan capybara staring straight at the viewer in a Santa hat, rendered on bare aged parchment with no border or caption. Loose, translucent sepia-umber watercolor washes bleed gently beneath hand-drawn dip-pen contour lines, fine diagonal crosshatching, and delicate fur-stroke ticks, while a faded madder-red hand-tinted Santa hat sits modestly perched on its broad boxy crown. Nearly motionless across a seamless 5-second loop, it offers only one slow heavy-lidded blink and the barest pom-pom droop.

## Visual Direction
- **Palette**: Antique iron-gall/sepia ink + hand-tinted naturalist watercolor washes:
  - Aged Parchment ground: `#e8dec6`
  - Sepia / Iron-Gall Dip-Pen Ink: `#2f241c` (variable delicate linework `0.55px–1.55px`, subtle double-pass sketchy contour)
  - Fur Washes: warm raw umber (`#9f815f`), translucent ochre highlight (`#c4aa82`), shadow wash (`#6e543b`), muzzle sepia tint (`#ad9272`)
  - Hand-Tinted Madder-Red Santa Hat: faded madder red (`#994139`), deeper carmine shadow wash (`#702b27`), unbleached cream brim/pom-pom (`#efe6d0`) with warm gray-sepia hatching (`#9b8e78`)
- **Canvas / Paper**: `[360, 360]` (`:square`, matching the geometric vector quartet). Tight shoulders-up bust floating cleanly on bare parchment with no border, floor line, or text.
- **Texture / Effects**: Whole-canvas `Studio::Effects.paper(stock: :parchment, grain: 0.4, discoloration: 0.28, crumple: 0.14)` with calm static ink (`boil: 0`).

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**:
  - Hand-drawn jittered contour helper (`Studio::Geometry.world_path` + deterministic `::Random.new(SEED)` subtle organic offsets)
  - Translucent multi-pass watercolor wash blotches (`opacity(0.28..0.55)`) slightly offset from the ink contour for authentic hand-tinted registration
  - Diagonal crosshatching & contour-following fur-tick arrays on cheeks, snout bridge, under-chin shadow, neck, and hat fold
  - Classic slit nostrils, flat horizontal mouth, and heavy-lidded bead eyes (no sparkle!)
- **Loop duration**: `5.0s` (`150` frames at 30 fps), `SEED = 9801`.
- **Deadpan micro-beat**: 98% frozen field-journal study; one slow heavy-lidded blink (`start_s: 2.2`, `in_s: 0.14`, `hold_s: 0.18`, `out_s: 0.22`) shaped with `Studio::Ease.window`, and a subtle `1.2px` pom-pom droop.
- **Interactivity / Audio**: None (silent looping plate).

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Bare aged parchment ground (`#e8dec6` + `Studio::Effects.paper`).
  2. Loose translucent watercolor wash underpainting for shoulders, ears, boxy head, and muzzle (subtle edge bleed).
  3. Directional sepia crosshatching & stipple shading along under-chin, temples, snout sides, and chest.
  4. Hand-drawn double-pass dip-pen sepia contours and delicate fur-stroke ticks (floating bust base fades organically with hatch strokes).
  5. Deadpan eyes with heavy-lidded animated blink (`Studio::Ease.window`).
  6. Modestly perched faded madder-red Santa hat wash, sepia fold crosshatching, cream brim wash, stippled pom-pom, and sketchy dip-pen outlines.
- **Deterministic seed & frame budget**: `SEED = 9801`, `5.0 * 30 = 150` frames (`<= 900`).
- **Visual QA checkpoints**:
  - `bin/export 98-naturalist-santa-capybara --at 2.45 --force` (mid-blink)
  - `bin/export 98-naturalist-santa-capybara --force` (primary `.svg` + `.html`)

## Export Targets
- [x] Standalone HTML (`bin/export 98-naturalist-santa-capybara`)
- [x] Static SVG keyframe at rest (`bin/export 98-naturalist-santa-capybara`)
- [x] Hero keyframe SVG — mid-blink (`bin/export 98-naturalist-santa-capybara --at 2.45`)

## Notes & Iterations
- v1: Built dip-pen sepia ink, crosshatching, stippling, and translucent watercolor wash portrait on bare aged parchment (`Studio::Effects.paper(stock: :parchment, ...)`), with slow deadpan blink (`2.2s`) and subtle pom-pom droop.
