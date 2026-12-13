# 04 — Kawaii Leek Dance

- **Slug**: `04-kawaii-leek-dance`
- **Collections**: Characters, Kawaii
- **Preset**: `square` (`[360, 360]` → `1080×1080`, `30` fps)
- **Canvas / Paper**: `[360, 360]` (1:1 Square, `scale: 3`)
- **FPS**: `30`
- **Duration**: `15.0s` (`450` frames, 2 scenes + 2 custom stateful transitions, seamless mega-loop)
- **Poster**: `{ scene: :happy_dance, t: 0.24 }`
- **Created**: 2026-12-07
- **Status**: Active

## Concept
A charming 15-second shared-world kawaii character sequence expanding `19-kawaii-blinking-leek`: the plump leek sits serenely on warm stationery paper blinking softly, performs a cutesy hop-up that reveals short stubby creamy-white arms and legs, breaks into an in-place bouncy groove surrounded by floating pastel musical notes, and closes the seamless loop with a bigger celebratory jump that tucks its limbs cleanly back into Frame 0.

## Visual Direction
- **Style & Finish**: Soft flat-pastel kawaii botanical illustration (`grain: false`) matching `19-kawaii-blinking-leek`, using lineless creamy-white stubby limbs (`#f7f4ea` + `#e8e0cc` shade) and crisp dark ink (`#2b2d42`) strictly for kawaii eyes and smiles.
- **Background**: Warm stationery paper (`#faf6ee`, `Studio::Palettes.bg(:paper)`), locked across every scene and transition.
- **Palettes**:
  - Bulb & stubby limbs: warm cream (`#f7f4ea`), soft cream highlight (`#fffdf8`), warm bulb shade (`#e8e0cc`), wispy rootlets (`#cfc3aa`), contact shadow (`#dfd6c3` / `#cfc4ae`)
  - Stalk & fanned leaves: pale celadon (`#dce6c6`), sage (`#a3b18a`), fresh leek green (`#7fa074`), leaf green (`#588157`), deep leaf shadow (`#3a5a40`)
  - Kawaii face: deep ink (`#2b2d42`), catchlights (`#ffffff`), pastel blush (`#ffb3c1`), happy open mouth (`#ff8fa3`)
  - Pastel musical notes: pastel pink (`#ff9ebb`), butter yellow (`#ffd166`), mint (`#80ed99`), sky blue (`#7cc6fe`), lavender (`#c8a2ff`)

## Scenes & Transitions
1. **IdleBlinks** (`5.0s` × `1` = `5.0s` / `150`f, `#faf6ee`) — Exact seated kawaii leek resting on warm paper with whisper-soft breathing, gentle leaf-tip sway, and crisp single + double blinks.
2. → **HopRevealTransition** (`1.4s` / `42`f) — Anticipation crouch → cutesy hop up (`24px` peak) → short stubby creamy-white legs and arms pop out mid-air with an `:out_back` spring as wispy rootlets tuck away → soft standing landing into happy `^ ^` eyes.
3. **HappyDance** (`7.0s` × `1` = `7.0s` / `210`f, `#faf6ee`) — In-place bouncy groove (14 double-time beats at 120 BPM) with squash-and-stretch bounce, symmetrical stubby arm pumps, cheeky half-time side-tilt wiggle, pleased `^ ^` eyes with brief delighted sparkly peeks, happy open mouth, and 6 colorful pastel beamed eighth notes & single notes floating upward around the leek.
4. → **TuckJumpTransition** (`1.6s` / `48`f) — Deep anticipation crouch → bigger celebratory jump (`36px` peak) → stubby arms and legs tuck cleanly back into the creamy bulb during descent while wispy rootlets unfold → cushioned seated landing right onto Frame 0 of `IdleBlinks`.

## Build Plan & Verification
- **Module namespace & file layout**:
  - Namespace: `KawaiiLeekDance`
  - Shared character rig: `sequences/04-kawaii-leek-dance/leek_world.rb` (`KawaiiLeekDance::World`)
  - Scenes: `sequences/04-kawaii-leek-dance/scenes/{idle_blinks,happy_dance}.rb`
  - Custom transitions: `sequences/04-kawaii-leek-dance/transitions/{hop_reveal,tuck_jump}.rb`
- **Verification**:
  - Lint with `bin/rubocop sequences/04-kawaii-leek-dance`
  - Headless export with `bundle exec bin/export 04-kawaii-leek-dance` generating `preview.html`, `player.html`, and `preview.svg`

## Export Targets
- [x] Timeline HTML preview & gallery player (`bundle exec bin/export 04-kawaii-leek-dance`)
- [x] Gallery poster SVG (`exports/sequences/04-kawaii-leek-dance/preview.svg`)
- [ ] Rendered MP4 video (`bin/render-sequence 04-kawaii-leek-dance --force`)

## Notes & Iterations
- v1: Built `04-kawaii-leek-dance` from locked thread choices (1B in-place bouncy groove, 2A lineless creamy-white stubby limbs, 15.0s / 450 frames at 30 fps) preserving the exact `:square` `[360, 360]` warm `:paper` aesthetic from `19-kawaii-blinking-leek`.
