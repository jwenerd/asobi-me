# 05 — Kawaii Leek Hi Liz Dance

- **Slug**: `05-kawaii-leek-hi-liz-dance`
- **Collections**: Characters, Kawaii
- **Preset**: `square` (`[360, 360]` → `1080×1080`, `30` fps)
- **Canvas / Paper**: `[360, 360]` (1:1 Square, `scale: 3`)
- **FPS**: `30`
- **Duration**: `18.3s` (`549` frames, 3 scenes + 3 custom stateful transitions, seamless mega-loop)
- **Poster**: `{ scene: :say_hi_liz, t: 0.45 }`
- **Created**: 2026-12-07
- **Status**: Active

## Concept
A charming 18.3-second shared-world kawaii character sequence combining `20-kawaii-leek-hi-liz` and `04-kawaii-leek-dance`: the plump leek sits serenely on warm stationery paper blinking softly, pops out its stubby creamy-white arms to wave enthusiastically while greeting `"hi liz"` in a bouncy white speech bubble, tucks the bubble away into a cutesy leg-revealing hop, breaks into an in-place bouncy groove surrounded by floating pastel musical notes, and closes the seamless loop with a celebratory tuck-in jump back to Frame 0.

## Visual Direction
- **Style & Finish**: Soft flat-pastel kawaii botanical illustration (`grain: false`) matching `19-kawaii-blinking-leek`, `20-kawaii-leek-hi-liz`, and `04-kawaii-leek-dance`, with lineless creamy-white stubby limbs (`#f7f4ea` + `#e8e0cc` shade), crisp dark ink (`#2b2d42`) eyes/outlines, and rounded lowercase vector lettering (`Fredoka-SemiBold.ttf` via `Studio::Typography`, `font: :cute`).
- **Background**: Warm stationery paper (`#faf6ee`, `Studio::Palettes.bg(:paper)`), locked across every scene and transition.
- **Palettes**:
  - Bulb & stubby limbs: warm cream (`#f7f4ea`), warm bulb shade (`#e8e0cc`), wispy rootlets (`#cfc3aa`), contact shadow (`#dfd6c3` / `#cfc4ae`)
  - Stalk & fanned leaves: pale celadon (`#dce6c6`), sage (`#a3b18a`), fresh leek green (`#7fa074`), leaf green (`#588157`), deep leaf shadow (`#3a5a40`)
  - Kawaii face & greeting mouth: deep ink (`#2b2d42`), catchlights (`#ffffff`), pastel blush (`#ffb3c1`), deep berry-ink mouth cavity (`#3d2638`), rosy tongue & dance mouth (`#ff8fa3`)
  - Speech bubble & typography: crisp white fill (`#ffffff`), warm paper drop shadow (`#dfd6c3`), deep ink (`#2b2d42`) border and `"hi liz"` vector glyphs
  - Pastel musical notes: pastel pink (`#ff9ebb`), butter yellow (`#ffd166`), mint (`#80ed99`), sky blue (`#7cc6fe`), lavender (`#c8a2ff`)

## Scenes & Transitions
1. **IdleBlinks** (`3.5s` × `1` = `3.5s` / `105`f, `#faf6ee`) — Seated kawaii leek resting on warm paper with whisper-soft breathing, gentle leaf-tip sway, and calm single + double blinks.
2. → **GreetOpenTransition** (`0.8s` / `24`f) — Happy perk-up: mouth opens into the rosy `"D"` greeting smile, stubby creamy-white arms spring out (`:out_back`) with the left arm lifting into a friendly wave (balancing the right-side bubble), the unified pill-and-tail white speech bubble pops out from the tail tip, and lowercase `"hi liz"` glyphs bounce in one-by-one.
3. **SayHiLiz** (`3.8s` × `1` = `3.8s` / `114`f, `#faf6ee`) — Seated leek waves its stubby left arm cheerfully with warming blush cheeks, rosy `"D"` smile, a happy double-blink, and the gently floating `"hi liz"` speech bubble.
4. → **WaveToHopTransition** (`1.6s` / `48`f) — Speech bubble tucks cleanly away into its tail tip as the greeting mouth closes and the leek dips into an anticipation crouch, hops up (`24px` peak), and pops out its stubby creamy-white legs mid-air while wispy rootlets tuck away, landing softly into `^ ^` eyes.
5. **HappyDance** (`7.0s` × `1` = `7.0s` / `210`f, `#faf6ee`) — In-place bouncy groove (14 double-time beats at 120 BPM) with squash-and-stretch bounce, symmetrical stubby arm pumps, cheeky half-time side-tilt wiggle, pleased `^ ^` eyes with sparkly open-eye peeks, happy open mouth, and 6 colorful pastel beamed & single eighth notes floating upward.
6. → **TuckJumpTransition** (`1.6s` / `48`f) — Deep anticipation crouch → celebratory jump (`36px` peak) → both arms and legs tuck cleanly back into the creamy bulb during descent while wispy rootlets unfold → cushioned seated landing seamlessly onto Frame 0 of `IdleBlinks`.

## Build Plan & Verification
- **Module namespace & file layout**:
  - Namespace: `KawaiiLeekHiLizDance`
  - Shared character, bubble & typography rig: `sequences/05-kawaii-leek-hi-liz-dance/leek_world.rb` (`KawaiiLeekHiLizDance::World`)
  - Scenes: `sequences/05-kawaii-leek-hi-liz-dance/scenes/{idle_blinks,say_hi_liz,happy_dance}.rb`
  - Custom transitions: `sequences/05-kawaii-leek-hi-liz-dance/transitions/{greet_open,wave_to_hop,tuck_jump}.rb`
- **Verification**:
  - Lint with `bin/rubocop sequences/05-kawaii-leek-hi-liz-dance`
  - Headless export with `bundle exec bin/export 05-kawaii-leek-hi-liz-dance` generating `preview.html`, `player.html`, and `preview.svg`

## Export Targets
- [x] Timeline HTML preview & gallery player (`bundle exec bin/export 05-kawaii-leek-hi-liz-dance`)
- [x] Gallery poster SVG (`exports/sequences/05-kawaii-leek-hi-liz-dance/preview.svg`)
- [ ] Rendered MP4 video (`bin/render-sequence 05-kawaii-leek-hi-liz-dance --force`)

## Notes & Iterations
- v1: Built `05-kawaii-leek-hi-liz-dance` from locked thread choices (`1A` new sequence `05`, `2C` early stubby-arm wave during `"hi liz"` followed by leg-reveal hop, `3A` `18.3s` / `549` frames at `30` fps), unifying `20-kawaii-leek-hi-liz` (`Studio::Typography` Fredoka `"hi liz"` speech bubble + rosy `"D"` greeting mouth) and `04-kawaii-leek-dance` (in-place bouncy groove + floating pastel musical notes + tuck-in jump) into one seamless shared-world mega-loop.
- v2: Removed the left-side `bulb_highlight` white gloss ellipse (and unused `BULB_LIGHT` constant) from `KawaiiLeekHiLizDance::World.render_body` while preserving `bulb_shade` so the cream bulb stays clean below the left eye across all scenes and transitions.
