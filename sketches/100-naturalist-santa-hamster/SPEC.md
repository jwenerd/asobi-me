# 100 — Naturalist Santa Hamster

- **Slug**: `100-naturalist-santa-hamster`
- **Collections**: Deadpan Santa Rodents, Botanical
- **Created**: 2026-12-19
- **Status**: Active
- **Canvas / Paper**: `[360, 360]`

## Concept
An 1800s explorer-naturalist field sketch of a wide-cheeked, unimpressed hamster staring straight ahead beneath an oversized slumped Santa hat, rendered on bare aged parchment with no border or caption. Loose honey-ochre and cream watercolor washes meet fine sepia dip-pen contour lines, stippled cheek pouches, and delicate crosshatching. Nearly frozen across a seamless 4.5-second loop, it offers only one slow blink, a faint cheek micro-inhale, and a single-whisker tick.

## Visual Direction
- **Palette**: Antique iron-gall/sepia ink + hand-tinted naturalist watercolor washes:
  - Aged Parchment ground: `#e8dec6`
  - Sepia / Iron-Gall Dip-Pen Ink: `#2f241c` (delicate variable linework `0.55px–1.55px`, sketchy double-pass contours)
  - Fur Washes: warm honey ochre (`#c79964`), toasted sienna shadow (`#966b41`), pale cream cheek/chest (`#efe4cd`), muted rose-sepia nose/ear tint (`#b58278`)
  - Hand-Tinted Madder-Red Santa Hat: faded madder red (`#994139`), deep carmine slump fold (`#702b27`), unbleached cream brim/pom-pom (`#efe6d0`) with sepia crosshatching (`#9b8e78`)
- **Canvas / Paper**: `[360, 360]` (`:square`). Tight shoulders-up bust floating cleanly on bare parchment with no border, floor line, or text.
- **Texture / Effects**: Whole-canvas `Studio::Effects.paper(stock: :parchment, grain: 0.4, discoloration: 0.28, crumple: 0.14)` with calm static ink (`boil: 0`).

## Motion / Object-to-Art Design
- **Core primitives / Ruby classes**:
  - Hand-drawn jittered contour helper (`Studio::Geometry.world_path` + `::Random.new(SEED)`)
  - Translucent multi-pass watercolor washes for the massively wide stuffed cheeks, small round ears, and compact shoulders
  - Fine curved contour hatching & stippling accentuating cheek pouch volume, plus delicate sepia fur ticks around crown and chin
  - Tiny unimpressed bead eyes, flat mouth line, and delicate fanning whiskers
- **Loop duration**: `4.5s` (`135` frames at 30 fps), `SEED = 10001`.
- **Deadpan micro-beat**: Slow deadpan blink (`start_s: 1.9`), faint cheek micro-inhale (`start_s: 2.6`), and single left-whisker tick (`start_s: 2.8`) via `Studio::Ease.window`.
- **Interactivity / Audio**: None (silent looping plate).

## Build Plan & Verification
- **Layer stack (back to front)**:
  1. Bare aged parchment ground (`#e8dec6` + `Studio::Effects.paper`).
  2. Shoulders and small round ears watercolor washes + sepia hatching & dip-pen contours.
  3. Wide stuffed-cheek head wash (scales subtly for micro-inhale), directional pouch stippling/crosshatching, sketchy contour lines, and nose/mouth inkwork.
  4. Delicate whiskers (top-left whisker ticks) and tiny heavy-lidded deadpan eyes (`Studio::Ease.window`).
  5. Oversized low-riding faded madder-red Santa hat wash, slumped carmine shadow fold, cream brim, stippled pom-pom, and sketchy dip-pen outlines.
- **Deterministic seed & frame budget**: `SEED = 10001`, `4.5 * 30 = 135` frames (`<= 900`).
- **Visual QA checkpoints**:
  - `bin/export 100-naturalist-santa-hamster --at 2.15 --force` (mid-blink)
  - `bin/export 100-naturalist-santa-hamster --force` (primary `.svg` + `.html`)

## Export Targets
- [x] Standalone HTML (`bin/export 100-naturalist-santa-hamster`)
- [x] Static SVG keyframe at rest (`bin/export 100-naturalist-santa-hamster`)
- [x] Hero keyframe SVG — mid-blink (`bin/export 100-naturalist-santa-hamster --at 2.15`)

## Notes & Iterations
- v1: Built dip-pen sepia ink, crosshatching, cheek stippling, and honey-ochre watercolor wash portrait on bare aged parchment, with slow blink (`1.9s`), cheek inhale (`2.6s`), and whisker tick (`2.8s`).
