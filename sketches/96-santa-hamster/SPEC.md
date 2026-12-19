# 96 — Santa Hamster

- **Slug**: `96-santa-hamster`
- **Collections**: Deadpan Santa Rodents, Minimalist
- **Created**: 2026-12-19
- **Status**: Active
- **Canvas / Paper**: `[360, 360]`

## Concept
A compact, dead-center geometric vector portrait of a hamster whose massively wide, stuffed cheeks form a broad dome beneath a low, heavy Santa hat. Part of the *Deadpan Santa Rodents* quartet, it pairs tiny unimpressed bead eyes, fine charcoal hairline ink, and muted honey-cream fur on a bare warm bone white square. Across a seamless 4.5-second loop, it remains almost frozen aside from one slow blink, a subtle single-whisker tick, and the faintest cheek inhale.

## Visual Direction
- **Palette**: Muted naturalistic fur tones + suite-shared holiday red & warm charcoal ink on bare warm bone white:
  - Warm Bone White background (`#f6f2e9`, clean vector — no `canvas_effect` or `Studio::Materials`)
  - Charcoal Hairline Ink (`#24211e`, uniform `1.35px` stroke weight)
  - Fur tones: muted honey-apricot (`#c99c6b`), deeper crown/ear shade (`#a87c4f`), soft cream cheek/chest planes (`#ece1cd`)
  - Shared Santa hat: deep holiday red (`#a62c2b`), folded shade (`#8e2221`), warm cream brim & pom-pom (`#efe9da`, shadow `#e2dac7`)
- **Canvas / Paper**: `[360, 360]` (`:square`). Tight shoulders-up crop, dead-center symmetry broken by the oversized slumped hat cone.

## Motion / Object-to-Art Design
- **Loop duration**: `4.5s` (`135` frames at 30 fps), `SEED = 9601`.
- **Deadpan micro-beat**: Slow deadpan blink (`start_s: 1.9`), single-whisker tick (`start_s: 2.8`), and faint cheek micro-inhale (`start_s: 2.6`) via `Studio::Ease.window`.
- **Interactivity / Audio**: None (silent pure looping SVG/HTML portrait).

## Export Targets
- [x] Standalone HTML (`bin/export 96-santa-hamster`)
- [x] Static SVG keyframe at rest (`bin/export 96-santa-hamster`)
- [x] Hero keyframe SVG — mid-blink (`bin/export 96-santa-hamster --at 2.15`)

## Notes & Iterations
- v1: Initial ultra-clean geometric vector portrait with uniform charcoal hairline ink on warm bone white `#f6f2e9`.
