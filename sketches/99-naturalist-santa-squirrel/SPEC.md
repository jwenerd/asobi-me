# 99 — Naturalist Santa Squirrel

- **Slug**: `99-naturalist-santa-squirrel`
- **Collections**: Deadpan Santa Rodents, Botanical
- **Created**: 2026-12-19
- **Status**: Active
- **Canvas / Paper**: `[360, 360]`

## Concept
An 1800s explorer-naturalist field sketch of a suspicious, deadpan squirrel staring straight at the viewer in a tilted Santa hat, rendered on bare aged parchment with no border or caption. Loose burnt-sienna watercolor washes bleed slightly outside hand-drawn sepia dip-pen contours, dense crosshatching, and crisp radiating tail-fur flicks. Nearly frozen across a seamless 5-second loop, it breaks stillness only with a single ear-tuft and whisker twitch plus a slow deadpan blink.

## Visual Direction
- **Palette**: Antique iron-gall/sepia ink + hand-tinted naturalist watercolor washes:
  - Aged Parchment ground: `#e8dec6`
  - Sepia / Iron-Gall Dip-Pen Ink: `#2f241c` (variable delicate linework `0.55px–1.55px`, sketchy double-pass contours)
  - Fur Washes: muted burnt sienna (`#a6633d`), golden-ochre highlight (`#cfa06c`), deep umber shadow (`#6d3f26`), cream chest/cheek wash (`#eae0c9`)
  - Hand-Tinted Madder-Red Santa Hat: faded madder red (`#994139`), deeper carmine fold (`#702b27`), unbleached cream brim/pom-pom (`#efe6d0`) with sepia hatching (`#9b8e78`)
- **Canvas / Paper**: `[360, 360]` (`:square`). Tight chest-up bust floating cleanly on bare parchment with no border, floor line, or text.
- **Texture / Effects**: Whole-canvas `Studio::Effects.paper(stock: :parchment, grain: 0.4, discoloration: 0.28, crumple: 0.14)` with calm static ink (`boil: 0`).

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**:
  - Hand-drawn jittered contour helper (`Studio::Geometry.world_path` + `::Random.new(SEED)`)
  - Multi-pass translucent washes for the bushy S-curve tail plume, upright tufted ears, cheeks, and pale chest
  - Radiating dip-pen fur flicks along the tail rim, ear tufts, and cheek ridges; crosshatched shadows under chin and hat brim
  - Fine variable-length sepia whiskers and deadpan heavy-lidded bead eyes (no sparkle)
- **Loop duration**: `5.0s` (`150` frames at 30 fps), `SEED = 9901`.
- **Deadpan micro-beat**: Crisp ear-tuft & right-whisker twitch (`start_s: 1.8`) and slow deadpan blink (`start_s: 3.1`) via `Studio::Ease.window`.
- **Interactivity / Audio**: None (silent looping plate).

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Bare aged parchment ground (`#e8dec6` + `Studio::Effects.paper`).
  2. Bushy tail plume watercolor wash + radiating sepia fur flicks & crosshatch interior behind right shoulder.
  3. Upright tufted ears (right ear pivots smoothly for the micro-twitch).
  4. Shoulders, cream chest, and head watercolor washes with soft edge bleed, sepia crosshatching, and sketchy dip-pen contours.
  5. Muzzle, delicate sepia whiskers, and heavy-lidded deadpan eyes (`Studio::Ease.window`).
  6. Tilted faded madder-red Santa hat wash, crosshatched fold, cream brim, and sketchy dip-pen outlines.
- **Deterministic seed & frame budget**: `SEED = 9901`, `5.0 * 30 = 150` frames (`<= 900`).
- **Visual QA checkpoints**:
  - `bin/export 99-naturalist-santa-squirrel --at 3.35 --force` (blink + twitch)
  - `bin/export 99-naturalist-santa-squirrel --force` (primary `.svg` + `.html`)

## Export Targets
- [x] Standalone HTML (`bin/export 99-naturalist-santa-squirrel`)
- [x] Static SVG keyframe at rest (`bin/export 99-naturalist-santa-squirrel`)
- [x] Hero keyframe SVG — mid-blink (`bin/export 99-naturalist-santa-squirrel --at 3.35`)

## Notes & Iterations
- v1: Built dip-pen sepia ink, crosshatching, radiating tail fur flicks, and burnt-sienna watercolor wash portrait on bare aged parchment, with ear/whisker twitch (`1.8s`) and slow blink (`3.1s`).
