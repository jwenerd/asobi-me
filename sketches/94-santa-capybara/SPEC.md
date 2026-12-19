# 94 — Santa Capybara

- **Slug**: `94-santa-capybara`
- **Collections**: Deadpan Santa Rodents, Minimalist
- **Created**: 2026-12-19
- **Status**: Active
- **Canvas / Paper**: `[360, 360]`

## Concept
A dead-center, shoulders-up geometric vector portrait of a capybara staring flatly into the camera like a seasoned bureaucrat sitting for a badge photo. Part of the *Deadpan Santa Rodents* quartet, it pairs ultra-clean drafting precision and uniform charcoal hairline ink on a bare warm bone white square with a modestly perched flat geometric Santa hat. Nearly frozen across a seamless 5-second loop, it offers only one unhurried heavy-lidded blink and the barest pom-pom droop.

## Visual Direction
- **Palette**: Muted naturalistic fur tones + suite-shared holiday red & warm charcoal ink on bare warm bone white:
  - Warm Bone White background (`#f6f2e9`, clean vector — no `canvas_effect` or `Studio::Materials`)
  - Charcoal Hairline Ink (`#24211e`, uniform `1.35px` stroke weight)
  - Fur tones: warm taupe/chestnut (`#9c7e62`), deeper snout/ear shadow (`#7d6148`), soft muzzle plane (`#b59a7e`)
  - Shared Santa hat: deep holiday red (`#a62c2b`), folded shade (`#8e2221`), warm cream brim & pom-pom (`#efe9da`, shadow `#e2dac7`)
- **Canvas / Paper**: `[360, 360]` (`:square`). Tight chest/shoulders-up crop, dead-center bilateral symmetry broken only by the modestly tilted Santa hat.

## Motion / Object-to-Art Design
- **Loop duration**: `5.0s` (`150` frames at 30 fps), `SEED = 9401`.
- **Deadpan micro-beat**: 98% frozen stare, one slow heavy-lidded blink (`start_s: 2.2`) shaped with `Studio::Ease.window`, and a subtle `1.2px` pom-pom droop.
- **Interactivity / Audio**: None (silent pure looping SVG/HTML portrait).

## Export Targets
- [x] Standalone HTML (`bin/export 94-santa-capybara`)
- [x] Static SVG keyframe at rest (`bin/export 94-santa-capybara`)
- [x] Hero keyframe SVG — mid-blink (`bin/export 94-santa-capybara --at 2.45`)

## Notes & Iterations
- v1: Initial ultra-clean geometric vector portrait with uniform charcoal hairline ink on warm bone white `#f6f2e9`.
