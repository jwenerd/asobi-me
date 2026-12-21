# 10 — The Great Acorn-Leek Mix-Up

- **Slug**: `10-great-acorn-leek-mixup`
- **Collections**: Characters, Kawaii
- **Preset**: `widescreen` (`[480, 270]` → `1920×1080`, `30` fps)
- **Canvas / Paper**: `[480, 270]` (16:9 widescreen storybook frame; safe inner margin `±216 × ±114`)
- **FPS**: `30`
- **Duration**: `46.37s` (`1391` frames, 7 single-pass narrative scenes + 6 stateful `MeadowBridge` transitions + 1 `BlackCut`, `loop: true` black-to-black wrap)
- **Poster**: `{ scene: :dance_party, t: 0.42 }`
- **Created**: 2026-12-20
- **Status**: Active

## Concept
Adapted from the serene kawaii blinking leek (`19-kawaii-blinking-leek`), this soft flat-pastel storybook sequence follows a plump leek and a small bunny through a chaotic meadow mix-up: a large swarm of squirrels mistakes the leek for a giant prize acorn and tries to haul it away, until the brave bunny rolls a stash of shiny acorns down the hill to rescue it. Once peace returns, a tiny squirrel in sunglasses pushes in a retro pastel boom box, presses Play, and turns the whole meadow into a joyful dance party before the leek waves goodbye under a small "The End" card.

## Visual Direction
- **Style & Finish**: Soft flat-pastel lineless kawaii illustration faithful to `19-kawaii-blinking-leek` — gentle layered botanical shading, soft elliptical ground shadows, rosy blush cheeks, glossy dark-ink oval eyes with dual white catchlights, and zero heavy outlines. Subtle flat-pastel storybook meadow scenery (distant rolling hills, soft foreground turf mound, tiny clover/daisies, drifting sky puffs) frames the cast without distracting from the silhouettes.
- **Cast Silhouettes**:
  - **Plump Kawaii Leek**: Exact faithful construction from `19-kawaii-blinking-leek` — creamy-white bulb (`#f7f4ea`, highlight `#fffdf8`, shade `#e8e0cc`), wispy rootlets (`#cfc3aa`), pale celadon sheath (`#dce6c6`), sage/fresh upper stalk (`#a3b18a` / `#7fa074`), three fanned tapered leaf blades (`#588157` / `#3a5a40` / `#92b082`), rosy blush (`#ffb3c1`), glossy dark-ink eyes (`#2b2d42`), and crisp single/double blinks.
  - **Small Bunny Rabbit**: Compact cream-blush lop-eared bunny (`#fdf7ef` body, `#e8ddd0` shade, `#f6c9d2` inner ears, tiny cotton tail, glossy ink eyes, pastel blush cheeks) — noticeably smaller than the leek so the duo reads with adorable scale contrast.
  - **Large Group of Squirrels**: 14 playful cinnamon/russet/warm-taupe squirrels (`#c98a5b`, `#b07246`, `#d9a47a`, `#8f5934`) with big curled fluffy tails, pointed ears, tiny rounded paws, and expressive darting eyes. Varied slightly in size, tint, and phase offset for lively crowd motion.
  - **Tiny Sunglasses Squirrel**: A slightly smaller confident squirrel wearing crisp rounded dark-ink sunglasses (`#2b2d42` with a tiny diagonal `#ffffff` shine bar) who pushes in the retro pastel boom box and presses Play.
  - **Retro Pastel Boom Box**: Rounded cream/mint/coral portable stereo (`#fffdf8` body, `#a3b18a` face band, `#ffb3c1` Play button accent, dual dark-ink speaker cones that thump on the beat, stubby angled antenna).
- **Palettes & Skies (6-digit hex, OKLab-blended across bridges)**:
  - S1 Morning (`#f4f1e6` sky, soft meadow greens `#dbe4c8` / `#c3d3a9` / `#a9be8b`) — starts with a gentle fade in from `#000000`
  - S2 Swarm Alert (`#f2ead3` warm butter-cream sky)
  - S3 Heist (`#f0dfd1` tense dusk-peach sky)
  - S4 Rescue (`#e9f0e4` bright resolve-mint sky)
  - S5 Boombox Entrance (`#f7ead7` cozy apricot golden-hour sky)
  - S6 Dance Party (`#fae8ce` warm golden-hour glow sky + pastel confetti `#ffb3c1`, `#ffd166`, `#a8dadc`, `#92b082`)
  - S7 The End (`#faf6ee` warm `:paper` matching `19-kawaii-blinking-leek`) — ends with a gentle fade out to `#000000`
- **Typography**: `"The End"` in S7 rendered with `Studio::Typography` using bundled local font `:cute` (`assets/fonts/Fredoka-SemiBold.ttf`) in soft deep ink (`#2b2d42`).
- **Grain & Seed**: `grain: false`, `seed: 1020`
- **Surface / Medium**: Clean crisp flat-pastel vector (`canvas_effect: nil`).
- **Framing & Safe Zones**: All main action stays inside `x ∈ [-216, 216]`, `y ∈ [-114, 114]`; ground horizon sits cleanly around `y = 46..58` in meadow scenes so heads, ears, and swaying leek leaves have generous sky breathing room.

## Scenes & Transitions
1. **MorningIntro** (`6.5s` × `1` = `6.5s` / `195`f, `#f4f1e6`) — Opens with a smooth fade in from `#000000` (`0.0s → 0.9s`). The plump kawaii leek sits serenely center-left (`x = -38`) with whisper-soft breathing, swaying leaves, and a calm single blink. The small bunny hops in gracefully from the right (`x = 180 → 52`), settles beside the leek, tilts its ears, and they exchange happy double-blinks.
2. → **Crossfade** (`0.8s` / `24`f) — Soft OKLab sky transition from morning cream `#f4f1e6` to warm butter-cream `#f2ead3`.
3. **SquirrelSwarm** (`5.5s` × `1` = `5.5s` / `165`f, `#f2ead3`) — Ears perk! Fourteen playful squirrels bound and peek in from the upper-left meadow ridge and far edge, tails flicking in staggered rhythms. Tiny pastel `"!"` and acorn-icon thought pops appear above them as they lock onto the plump leek with eager wide eyes. The leek blinks nervously; the bunny tucks closer.
4. → **Crossfade** (`0.6s` / `18`f) — Brisk OKLab sky shift into tense dusk-peach `#f0dfd1`.
5. **LeekHeist** (`6.5s` × `1` = `6.5s` / `195`f, `#f0dfd1`) — Comedic conflict! The squirrel swarm crowds around the leek, playfully hoisting and tilting it sideways (`-14° ↔ +8°` wobble) as they heave it left across the meadow (`x = -38 → -112`). The leek blinks wide-eyed in startled surprise while waving its rootlets and leaves; the small bunny stamps a determined foot and perks its ears with a resolute expression.
6. → **Crossfade** (`0.6s` / `18`f) — Uplifting OKLab shift into bright resolve-mint `#e9f0e4`.
7. **AcornRescue** (`7.0s` × `1` = `7.0s` / `210`f, `#e9f0e4`) — 4-beat comedic rescue: (1) bunny shouts with radiating coral/amber comic arc lines to grab attention; (2) all 14 squirrels freeze and turn around in a staggered wave with `?` pops; (3) bunny winds up with a golden acorn held aloft and launches 4 acorns in a high parabolic sky arc overhead with an amber dotted motion trail; (4) squirrels whip left and stampede after the acorns while the freed leek drops safely upright with a relieved double-blink and bunny hops beside it.
8. → **Crossfade** (`0.7s` / `21`f) — Warm OKLab glow into cozy apricot golden-hour `#f7ead7`.
9. **BoomboxEntrance** (`5.5s` × `1` = `5.5s` / `165`f, `#f7ead7`) — Peace returns as leek and bunny watch curiously from center-left and right. A tiny squirrel wearing dark-ink sunglasses struts in from the right **pushing** the chunky retro pastel boom box (`x = 205 → 0`) with determined little leaning shoves, parks it dead-center, wipes its brow, reaches a paw onto the coral top **Play** button, and **presses it** (`t ≈ 0.78`) with a crisp tactile depression, sparkle burst, and first speaker thump!
10. → **Crossfade** (`0.3s` / `9`f) — Snappy beat-drop transition into glowing golden-hour `#fae8ce`.
11. **DanceParty** (`7.0s` × `1` = `7.0s` / `210`f, `#fae8ce`) — Happy-ending finale! Driven by a steady `120 BPM` (`2 Hz`) beat pulse, the boom box speaker cones thump and emit expanding soft pastel sound rings. The plump leek bounces and sways its fanned leaves joyfully, the small bunny hops and wiggles its ears in sync, the sunglasses squirrel grooves proudly beside the boom box, and the whole swarm of squirrels returns across the background and sides to bob, bounce, and wave fluffy tails amid drifting pastel music notes (`♪`, `♫`) and gentle confetti specks.
12. → **Crossfade** (`0.8s` / `24`f) — Soft wind-down back to serene warm stationery-cream `#faf6ee`.
13. **TheEndCard** (`4.5s` × `1` = `4.5s` / `135`f, `#faf6ee`) — Quiet signature epilogue echoing `19-kawaii-blinking-leek`. Just the plump leek centered gently on warm `:paper` (`x = 0`), blinking warmly and tilting/waving its right leaf in a sweet goodbye (`1.0s → 2.9s`). Small `"The End"` text fades softly in beneath/beside the leek via `Studio::Typography` (`:cute` / Fredoka SemiBold), holds briefly, then the entire frame smoothly fades to `#000000` (`3.3s → 4.5s`).
14. → **Cut** (`0.1s` / `3`f) — Pure black-to-black seamless wrap from S7's faded-out `#000000` back into S1's fade-in from `#000000`.

## Build Plan & Verification
- **Module namespace & file layout**:
  - Namespace: `GreatAcornLeekMixup` (prevents `Kernel.load` collisions with `04-kawaii-leek-dance`, `05-kawaii-leek-hi-liz-dance`, and other sequences)
  - Shared cast, props, and meadow helpers: `sequences/10-great-acorn-leek-mixup/world.rb` (kept outside `scenes/`, loaded via `require_relative`)
  - Scenes (`sequences/10-great-acorn-leek-mixup/scenes/`):
    - `01_morning_intro.rb` (`GreatAcornLeekMixup::MorningIntro`)
    - `02_squirrel_swarm.rb` (`GreatAcornLeekMixup::SquirrelSwarm`)
    - `03_leek_heist.rb` (`GreatAcornLeekMixup::LeekHeist`)
    - `04_acorn_rescue.rb` (`GreatAcornLeekMixup::AcornRescue`)
    - `05_boombox_entrance.rb` (`GreatAcornLeekMixup::BoomboxEntrance`)
    - `06_dance_party.rb` (`GreatAcornLeekMixup::DanceParty`)
    - `07_the_end.rb` (`GreatAcornLeekMixup::TheEndCard`)
  - Sequence manifest: `sequences/10-great-acorn-leek-mixup/sequence.rb`
- **Contracts & determinism**:
  - Every scene subclasses `Studio::Sequence::Scene`, returns a 6-digit hex string from `#background`, returns `Asobi::Art` from `#render(t)` (`t ∈ [0, 1)`), and never calls `show`.
  - Reuse shared `lib/studio/` primitives: `Studio.compose`, `Studio::Ease` (`window`, `periodic_pulse`, `attack_decay`, `lerp`, `lerp_angle`, `apply`), `Studio::Color` (`lerp_palette`, `lerp`), `Studio::Geometry` (`world_path`, `cubic_bezier`, `cubic_point`, `tapered_ribbon`, `ellipse_points`), `Studio::Typography.text` (`font: :cute`), and `rng(:subkey)`.
  - Use a full-bleed black fade veil (`Asobi.rect` / `polygon` in `#000000` with animated `opacity`) at the opening of S1 and closing of S7, and pass `#000000` on the final closing cut so the loop wraps cleanly black-to-black.
- **Visual QA checkpoints**:
  - Poster SVG: `exports/sequences/10-great-acorn-leek-mixup/preview.svg` (`poster: { scene: :dance_party, t: 0.42 }`)
  - Timeline HTML (`exports/sequences/10-great-acorn-leek-mixup/preview.html`): inspect start/mid/end of all 7 scenes and transition midpoints, confirming:
    - S1 fades in smoothly from black and matches `19-kawaii-blinking-leek`'s soft kawaii charm
    - S2 & S3 clearly read the large squirrel crowd (14 squirrels) and comedic leek tilt/heist
    - S4 rolling acorns arc smoothly across the slope and squirrels visibly peel off to chase them
    - S5 sunglasses squirrel clearly pushes the boom box and presses the Play button
    - S6 dance party feels lively, balanced, and rhythmic with notes and confetti inside safe zones
    - S7 leek leaf-wave goodbye + small `"The End"` in Fredoka SemiBold renders crisply and fades cleanly to black

## Export Targets
- [x] Timeline HTML preview & gallery player (`bin/export 10-great-acorn-leek-mixup --force`)
- [x] Gallery poster SVG (`exports/sequences/10-great-acorn-leek-mixup/preview.svg`)
- [ ] Rendered MP4 video (`bin/render-sequence 10-great-acorn-leek-mixup --force`)

## Notes & Iterations
- Spec created via `sequence-grill` adapting `sketches/19-kawaii-blinking-leek` into a 45.4s storybook widescreen sequence with a small bunny, a swarm of 14 squirrels, a sunglasses squirrel pushing in a retro boom box and pressing Play, a meadow dance party finale, and a waving leek "The End" fade-out / fade-in loop.
- v1: Initial build of `world.rb`, 7 scene files (`01_morning_intro.rb` – `07_the_end.rb`), and `sequence.rb`. Fixed `Asobi::Art#scale(width:, height:)`, `Asobi.circle(...).outlined(...)`, and `Studio::Typography` `valign: :center`. Exported 11 keyframe PNGs and ran a critical visual review agent pass.
- v2: Addressed all 4 CRITICAL and 6 MODERATE/MINOR findings from the critical review agent: moved the boom box Play button to the right side and animated the sunglasses squirrel hopping onto the top-right edge to press it directly; hoisted the leek higher (`y = 44`) and parted the squirrel crew in S3 (removing the stray right-side squirrel); split S4 chasing squirrels into organic back/front bands with grounded rolling acorn contact shadows; widened S2/S6 squirrel spacing and kept S2 `!` alert pops visible; moved S1's bunny further off-screen right for a pure leek fade-in; nudged sunglasses and deepened boom box shadow; added curved goodbye wave arcs in S7; softened leek collar overlaps. Re-verified in Round 2 review (`SHIP IT`).
- v3: Replaced every `:crossfade` with stateful shared-world `MeadowBridge` transitions (`transitions/meadow_bridge.rb`) and `BlackCut` (`transitions/black_cut.rb`) matching `02-four-seasons-tree`. Added canonical `World.default_state`, `interpolate_state`, and `render_state` with consistent 14-squirrel IDs across `swarm_roster`, `HEIST_OFFSETS`, and `PARTY_SPOTS`. Kept the sunglasses squirrel perched on top of the boom box as DJ in S6, implemented the Spotlight Glide for S6 → S7, fixed the stray early pink sound ring and boom box edge fade in S4 → S5, and verified 7/7 seam strips clean via the Critical Visual Reviewer (`PASS`).
- v4: Rebuilt `acorn_rescue` (`6.0s → 7.0s`, total `46.37s / 1391f`) into a clear 4-beat rescue: bunny `:shout` expression + radiating comic lines (`World.render_shout_lines`), staggered squirrel turn-around with `?` pops (`World.render_question_mark`), wind-up holding a golden acorn clear of its ears, high parabolic toss with warm amber dotted trail, and fleeing squirrels kept behind the dropping leek so its startled expression stays clear. Verified via Critical Visual Reviewer.
- v5: Anchored `the_end` goodbye wave arcs directly into the right leaf's local coordinate frame (`pivot [12, -120]`, scaled by `0.60 * breath_scale` around `[0, 50]`), pulsing opacity mid-stroke (`cos` velocity) so they track the waving leaf tip on every frame.
