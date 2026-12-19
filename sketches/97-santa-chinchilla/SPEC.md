# 97 — Santa Chinchilla

- **Slug**: `97-santa-chinchilla`
- **Collections**: Deadpan Santa Rodents, Minimalist
- **Created**: 2026-12-19
- **Status**: Active
- **Canvas / Paper**: `[360, 360]`

## Concept
A velvety, ultra-geometric vector portrait of a chinchilla reduced to crisp teardrop proportions and a pair of oversized round satellite ears. Part of the *Deadpan Santa Rodents* quartet, its snug ceremonial Santa hat sits wedged high between the ears above serene, unimpressed bead eyes and long fanning whiskers on a bare warm bone white square. Across a seamless 5.5-second loop, stillness holds except for one tiny satellite-ear flick and a slow heavy blink.

## Visual Direction
- **Palette**: Muted naturalistic fur tones + suite-shared holiday red & warm charcoal ink on bare warm bone white:
  - Warm Bone White background (`#f6f2e9`, clean vector — no `canvas_effect` or `Studio::Materials`)
  - Charcoal Hairline Ink (`#24211e`, uniform `1.35px` stroke weight)
  - Fur tones: muted dove-slate gray (`#939598`), deeper crown/shadow (`#727579`), soft chest/cheek plane (`#cfd1d3`), blush-taupe inner ear (`#c9aba6`)
  - Shared Santa hat: deep holiday red (`#a62c2b`), folded shade (`#8e2221`), warm cream brim & pom-pom (`#efe9da`, shadow `#e2dac7`)
- **Canvas / Paper**: `[360, 360]` (`:square`). Tight chest-up crop, dead-center symmetry broken by the snugly wedged tipped hat and ear flick.

## Motion / Object-to-Art Design
- **Loop duration**: `5.5s` (`165` frames at 30 fps), `SEED = 9701`.
- **Deadpan micro-beat**: Tiny rotation flick of the right satellite ear (`start_s: 2.0`) and a slow unimpressed blink (`start_s: 3.6`) via `Studio::Ease.window`.
- **Interactivity / Audio**: None (silent pure looping SVG/HTML portrait).

## Export Targets
- [x] Standalone HTML (`bin/export 97-santa-chinchilla`)
- [x] Static SVG keyframe at rest (`bin/export 97-santa-chinchilla`)
- [x] Hero keyframe SVG — ear flick & blink (`bin/export 97-santa-chinchilla --at 3.85`)

## Notes & Iterations
- v1: Initial ultra-clean geometric vector portrait with uniform charcoal hairline ink on warm bone white `#f6f2e9`.
