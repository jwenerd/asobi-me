# Granville, OH — 24 Hours on Broadway

- **Slug**: `granville-24-hours`
- **Collections**: Architecture, Voxel, Print
- **Created**: 2026-12-30
- **Status**: Active

## Concept
Four locked-camera storybook street slices celebrating East Broadway in historic Granville, Ohio across a full 24-hour cycle. Rendered edge-to-edge with borderless full-bleed `boil: 6` risograph texture, steady 3/4 architectural views linger on Doric columns, red Federal porches, sandstone Tudor gables, and lantern-lit village storefronts.

## Shared Spine
- **Progression axis**: 24-hour village light arc (Morning → Noon → Golden Dusk → Lantern Night)
- **Canvas / Aspect**: `[360, 360]` uniform square, borderless full-bleed
- **Loop & Boil**: `16.0s` (`480` frames at 30 fps), `boil: 6`
- **Medium / Effects**: `Studio::Effects.risograph(grain: 0.16, misregistration: 0.24, ink_bleed: 0.14, boil: 6)`
- **Camera / Framing**: Locked 3/4 architectural vignettes (zero spinning camera)
- **Shared Kit**: none (self-contained sketches)

## Members
1. `128-granville-st-lukes-morning` — St. Luke's Greek Revival temple in fresh morning light
2. `129-granville-buxton-inn-noon` — Buxton Inn red Federal facade & two-story white porch at midday
3. `130-granville-inn-sunset` — Granville Inn sandstone Tudor gables in golden dusk
4. `131-granville-broadway-night` — East Broadway brick storefronts lit by warm globe streetlamps

## Notes & Iterations
- Manifest retrofitted from `ideas/concepts/granville-twenty-four-hours.md`.
