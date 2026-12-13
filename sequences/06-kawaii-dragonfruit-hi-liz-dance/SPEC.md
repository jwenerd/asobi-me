# 06 — Kawaii Dragonfruit Hi Liz Dance

- **Slug**: `06-kawaii-dragonfruit-hi-liz-dance`
- **Collections**: Characters, Kawaii
- **Preset**: `square` (`[360, 360]` → `1080×1080`, `30` fps)
- **Canvas / Paper**: `[360, 360]` (1:1 Square, `scale: 3`)
- **FPS**: `30`
- **Duration**: `18.3s` (`549` frames, 3 scenes + 3 custom stateful transitions, seamless mega-loop)
- **Poster**: `{ scene: :say_hi_liz, t: 0.45 }`
- **Created**: 2026-12-08
- **Status**: Active

## Concept
A halved kawaii dragonfruit variation of `05-kawaii-leek-hi-liz-dance` with identical 18.3-second beat-for-beat choreography: the plump cut-open dragonfruit sits serenely on warm stationery paper blinking from its seed-speckled white inner flesh while its lime-tipped magenta scale fins sway gently, pops out its stubby magenta-pink arms to wave enthusiastically while greeting `"hi liz"` in a bouncy white speech bubble, tucks the bubble away into a leg-revealing hop, breaks into an in-place bouncy groove surrounded by floating pastel musical notes, and closes the seamless loop with a celebratory tuck-in jump back to Frame 0.

## Visual Direction
- **Style & Finish**: Soft flat-pastel kawaii botanical illustration (`grain: false`) matching `05-kawaii-leek-hi-liz-dance`, with a cut-open halved dragonfruit silhouette, lineless magenta-pink stubby limbs (`#e84a7f` + `#cf366b` shade), bright white seed-speckled inner flesh (`#ffffff`) forming the face, crisp dark ink (`#2b2d42`) eyes/seeds/outlines, and rounded lowercase vector lettering (`Fredoka-SemiBold.ttf` via `Studio::Typography`, `font: :cute`).
- **Background**: Warm stationery paper (`#faf6ee`, `Studio::Palettes.bg(:paper)`), locked across every scene and transition.
- **Palettes**:
  - Outer rind & stubby limbs: vivid pastel magenta-pink (`#e84a7f`), deep magenta shade (`#cf366b`), soft pink inner rim (`#f47ca3`), contact shadow (`#dfd6c3` / `#cfc4ae`)
  - Outer scale fins: magenta base (`#e84a7f` / `#d83d73`), fresh lime-green tips (`#8ac926`), bright lime highlight (`#a7db4d`)
  - Inner flesh & seeds: crisp white flesh (`#ffffff`), subtle warm flesh shade (`#f2efe8`), halo-clustered dark ink seeds (`#2b2d42`)
  - Kawaii face & greeting mouth: deep ink (`#2b2d42`), catchlights (`#ffffff`), pastel blush (`#ffb3c1`), deep berry-ink mouth cavity (`#3d2638`), rosy tongue & dance mouth (`#ff8fa3`)
  - Speech bubble & typography: crisp white fill (`#ffffff`), warm paper drop shadow (`#dfd6c3`), deep ink (`#2b2d42`) border and `"hi liz"` vector glyphs
  - Pastel musical notes: pastel pink (`#ff9ebb`), butter yellow (`#ffd166`), mint (`#80ed99`), sky blue (`#7cc6fe`), lavender (`#c8a2ff`)

## Scenes & Transitions
1. **IdleBlinks** (`3.5s` × `1` = `3.5s` / `105`f, `#faf6ee`) — Seated halved dragonfruit resting on warm paper with whisper-soft breathing, gentle lime-tipped fin sway, and calm single + double blinks on its white inner face.
2. → **GreetOpenTransition** (`0.8s` / `24`f) — Happy perk-up: mouth opens into the rosy `"D"` greeting smile, stubby magenta-pink arms spring out (`:out_back`) with the left arm lifting into a friendly wave, the unified pill-and-tail white speech bubble pops out from the tail tip, and lowercase `"hi liz"` glyphs bounce in one-by-one.
3. **SayHiLiz** (`3.8s` × `1` = `3.8s` / `114`f, `#faf6ee`) — Seated dragonfruit waves its stubby left arm cheerfully with warming blush cheeks, rosy `"D"` smile, a happy double-blink, and the gently floating `"hi liz"` speech bubble.
4. → **WaveToHopTransition** (`1.6s` / `48`f) — Speech bubble tucks cleanly away into its tail tip as the greeting mouth closes and the dragonfruit dips into an anticipation crouch, hops up (`24px` peak), and pops out its stubby magenta-pink legs mid-air, landing softly into `^ ^` eyes.
5. **HappyDance** (`7.0s` × `1` = `7.0s` / `210`f, `#faf6ee`) — In-place bouncy groove (14 double-time beats at 120 BPM) with squash-and-stretch bounce, symmetrical stubby arm pumps, cheeky half-time side-tilt wiggle, pleased `^ ^` eyes with sparkly open-eye peeks, happy open mouth, and 6 colorful pastel beamed & single eighth notes floating upward.
6. → **TuckJumpTransition** (`1.6s` / `48`f) — Deep anticipation crouch → celebratory jump (`36px` peak) → both arms and legs tuck cleanly back into the magenta rind during descent → cushioned seated landing seamlessly onto Frame 0 of `IdleBlinks`.

## Build Plan & Verification
- **Module namespace & file layout**:
  - Namespace: `KawaiiDragonfruitHiLizDance`
  - Shared character, bubble & typography rig: `sequences/06-kawaii-dragonfruit-hi-liz-dance/dragonfruit_world.rb` (`KawaiiDragonfruitHiLizDance::World`)
  - Scenes: `sequences/06-kawaii-dragonfruit-hi-liz-dance/scenes/{idle_blinks,say_hi_liz,happy_dance}.rb`
  - Custom transitions: `sequences/06-kawaii-dragonfruit-hi-liz-dance/transitions/{greet_open,wave_to_hop,tuck_jump}.rb`
- **Verification**:
  - Lint with `bin/rubocop sequences/06-kawaii-dragonfruit-hi-liz-dance`
  - Headless export with `bundle exec bin/export 06-kawaii-dragonfruit-hi-liz-dance` generating `preview.html`, `player.html`, and `preview.svg`

## Export Targets
- [x] Timeline HTML preview & gallery player (`bundle exec bin/export 06-kawaii-dragonfruit-hi-liz-dance`)
- [x] Gallery poster SVG (`exports/sequences/06-kawaii-dragonfruit-hi-liz-dance/preview.svg`)
- [ ] Rendered MP4 video (`bin/render-sequence 06-kawaii-dragonfruit-hi-liz-dance --force`)

## Notes & Iterations
- v1: Built `06-kawaii-dragonfruit-hi-liz-dance` mirroring `05-kawaii-leek-hi-liz-dance` beat-for-beat (`18.3s` / `549` frames at `30` fps, `:square` `[360, 360]`) with a cut-open halved dragonfruit hero (vivid magenta-pink rind, swaying lime-tipped outer scale fins, bright white inner flesh with halo-clustered dark ink seeds leaving the face center crisp, matching magenta-pink stubby arms & legs, Fredoka `"hi liz"` speech bubble, and floating pastel musical notes).
