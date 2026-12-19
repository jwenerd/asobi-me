# 101 — Naturalist Santa Chinchilla

- **Slug**: `101-naturalist-santa-chinchilla`
- **Collections**: Deadpan Santa Rodents, Botanical
- **Created**: 2026-12-19
- **Status**: Active
- **Canvas / Paper**: `[360, 360]`

## Concept
An 1800s explorer-naturalist field sketch of a velvety chinchilla with oversized satellite ears and a snug ceremonial Santa hat, staring blankly straight ahead on bare aged parchment with no border or caption. Soft dove-gray and silver watercolor washes mingle beneath delicate sepia dip-pen contour lines, fine crosshatched shadows, and dramatic long ink whiskers reaching into the open page. Across a seamless 5.5-second loop, stillness holds except for one tiny satellite-ear flick and a slow unimpressed blink.

## Visual Direction
- **Palette**: Antique iron-gall/sepia ink + hand-tinted naturalist watercolor washes:
  - Aged Parchment ground: `#e8dec6`
  - Sepia / Iron-Gall Dip-Pen Ink: `#2f241c` (delicate variable linework `0.55px–1.55px`, sketchy double-pass contours)
  - Fur Washes: muted dove-slate wash (`#959490`), soft silver-cream cheek/chest (`#d5d1c6`), deep charcoal-sepia shadow (`#69655f`), dusty blush-taupe inner ear (`#c2a39b`)
  - Hand-Tinted Madder-Red Santa Hat: faded madder red (`#994139`), deeper carmine fold (`#702b27`), unbleached cream brim/pom-pom (`#efe6d0`) with sepia crosshatching (`#9b8e78`)
- **Canvas / Paper**: `[360, 360]` (`:square`). Tight chest-up bust floating cleanly on bare parchment with no border, floor line, or text.
- **Texture / Effects**: Whole-canvas `Studio::Effects.paper(stock: :parchment, grain: 0.4, discoloration: 0.28, crumple: 0.14)` with calm static ink (`boil: 0`).

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**:
  - Hand-drawn jittered contour helper (`Studio::Geometry.world_path` + `::Random.new(SEED)`)
  - Oversized round satellite ears with delicate veined sepia inner-ear lines and translucent blush-taupe washes
  - Soft layered plush fur washes, ultra-fine diagonal crosshatching under the chin and between the ears, and faint edge fur-stroke ticks
  - Dramatic long gently-tapered sepia whiskers sweeping across the parchment, paired with serene heavy-lidded deadpan eyes (no sparkle)
- **Loop duration**: `5.5s` (`165` frames at 30 fps), `SEED = 10101`.
- **Deadpan micro-beat**: Subtle rotation flick of the right satellite ear (`start_s: 2.0`) and slow heavy blink (`start_s: 3.6`) via `Studio::Ease.window`.
- **Interactivity / Audio**: None (silent looping plate).

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Bare aged parchment ground (`#e8dec6` + `Studio::Effects.paper`).
  2. Oversized satellite ears watercolor washes, blush inner dishes, delicate veined hatch lines (right ear pivots for the micro-flick).
  3. Teardrop shoulders and head washes with subtle edge bleed, plush sepia crosshatching, sketchy double-pass dip-pen contours, and delicate fur ticks.
  4. Long sweeping sepia whiskers and serene heavy-lidded deadpan eyes (`Studio::Ease.window`).
  5. Snug high-riding faded madder-red Santa hat wash, carmine fold crosshatching, cream brim, stippled pom-pom, and sketchy dip-pen outlines.
- **Deterministic seed & frame budget**: `SEED = 10101`, `5.5 * 30 = 165` frames (`<= 900`).
- **Visual QA checkpoints**:
  - `bin/export 101-naturalist-santa-chinchilla --at 3.85 --force` (blink + ear flick)
  - `bin/export 101-naturalist-santa-chinchilla --force` (primary `.svg` + `.html`)

## Export Targets
- [x] Standalone HTML (`bin/export 101-naturalist-santa-chinchilla`)
- [x] Static SVG keyframe at rest (`bin/export 101-naturalist-santa-chinchilla`)
- [x] Hero keyframe SVG — mid-blink (`bin/export 101-naturalist-santa-chinchilla --at 3.85`)

## Notes & Iterations
- v1: Built dip-pen sepia ink, veined satellite ears, long sweeping whiskers, and dove-slate watercolor wash portrait on bare aged parchment, with ear flick (`2.0s`) and slow blink (`3.6s`).
