# 95 — Santa Squirrel

- **Slug**: `95-santa-squirrel`
- **Collections**: Deadpan Santa Rodents, Minimalist
- **Created**: 2026-12-19
- **Status**: Active
- **Canvas / Paper**: `[360, 360]`

## Concept
A dead-center, chest-up geometric vector portrait of a squirrel holding absolute, suspicious composure. Part of the *Deadpan Santa Rodents* quartet, its crisp cheeks, upright tufted ears peeking past a tilted Santa hat brim, and calm sculpted plume of bushy tail rising behind one shoulder sit on a bare warm bone white square with uniform charcoal hairline ink. Across a seamless 5-second loop, the portrait stays almost frozen except for one crisp ear/whisker twitch and a slow deadpan blink.

## Visual Direction
- **Palette**: Muted naturalistic fur tones + suite-shared holiday red & warm charcoal ink on bare warm bone white:
  - Warm Bone White background (`#f6f2e9`, clean vector — no `canvas_effect` or `Studio::Materials`)
  - Charcoal Hairline Ink (`#24211e`, uniform `1.35px` stroke weight)
  - Fur tones: muted russet (`#a86a43`), deeper tail/ear shade (`#854e2e`), soft cream chest/muzzle (`#e7dccb`)
  - Shared Santa hat: deep holiday red (`#a62c2b`), folded shade (`#8e2221`), warm cream brim & pom-pom (`#efe9da`, shadow `#e2dac7`)
- **Canvas / Paper**: `[360, 360]` (`:square`). Tight chest/shoulders-up crop, dead-center symmetry subtly broken by the jaunty tilted hat and behind-shoulder tail plume.

## Motion / Object-to-Art Design
- **Loop duration**: `5.0s` (`150` frames at 30 fps), `SEED = 9501`.
- **Deadpan micro-beat**: Crisp ear-tuft & whisker twitch (`start_s: 1.8`) followed by a slow, flat blink (`start_s: 3.1`) via `Studio::Ease.window`.
- **Interactivity / Audio**: None (silent pure looping SVG/HTML portrait).

## Export Targets
- [x] Standalone HTML (`bin/export 95-santa-squirrel`)
- [x] Static SVG keyframe at rest (`bin/export 95-santa-squirrel`)
- [x] Hero keyframe SVG — whisker twitch & blink (`bin/export 95-santa-squirrel --at 3.35`)

## Notes & Iterations
- v1: Initial ultra-clean geometric vector portrait with uniform charcoal hairline ink on warm bone white `#f6f2e9`.
