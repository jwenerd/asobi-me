# 02 — Four Seasons Tree

- **Slug**: `02-four-seasons-tree`
- **Collections**: Botanical
- **Preset**: `reel` (`[270, 480]` → `1080×1920`, `30` fps)
- **Canvas / Paper**: `[270, 480]` (9:16 Instagram Reel, `scale: 4`)
- **FPS**: `30`
- **Duration**: `23.1s` (`693` frames, 6 seasonal chapters + 6 seamless bridges, mega-loop)
- **Poster**: `{ scene: :summer, t: 0.45 }`
- **Created**: 2026-12-06
- **Status**: Active

## Concept
A simple, pure flat 2D looping animation of a single tree with organic 3-tier branching and small individual almond leaves standing on a gentle hill, cycling through Summer, Autumn, Leaf Fall, Winter, Spring Thaw, and Spring with cute kawaii visitors in vertical 9:16 Reel framing.

## Visual Direction
- **Style & Finish**: Pure flat 2D lineless shapes — single flat color per surface, zero outlines/shading/highlights/halos, and `grain: false`. Thin minimal dark strokes (`#4a3728`) are reserved strictly for tiny kawaii smiles, cozy closed eyes (`^ ^`), snowman twig arms, flower stems, and the snake's forked tongue.
- **Tree & Leaves**: 3-tier organic flat branching (tapered trunk → 5 primary limbs → 17 secondary twigs → 5 tertiary forklets, flat bark `#82573c`) with ~100 small pointed almond leaves (`Asobi.petal`, seeded from `stage.rng(:four_seasons_canopy)`) woven behind and in front of the branches so the open branching skeleton remains cleanly readable.
- **Palettes & Skies**:
  - Skies (6-digit hex for OKLab blending): Summer `#9ad8ff`, Autumn `#fcd9b6`, Leaf Fall `#dcd1e0`, Winter `#cbe1f2`, Spring Thaw `#b6e4f8`, Spring `#a0e4ff`
  - Single convex hill: Summer `#72c464`, Autumn `#9fb053`, Leaf Fall / Winter base `#ada36b` (snow `#f4f9fd`), Spring `#78cf63`
  - Leaves: Summer `#4ea854` / `#61bc5f` / `#3e9348`, Autumn `#e66242` / `#f29132` / `#f4bd46`, Spring `#7ad656` / `#62c250` / `#92e26a`
- **Sky & Framing**: Flat kawaii sun (`[-74, -134]`), one single drifting flat white cloud (`Asobi.cloud(44)`), and centered tree rooted at `[0, +96]` on the hill crest (`y ≈ +84`), keeping all seasonal characters comfortably inside Instagram Reel's safe middle band (`y ∈ [-168, +134]`, clear of top 15%, bottom 22%, and lower-right rail).

## Scenes & Transitions
1. **Summer** (`3.5s` × `1` = `3.5s` / `105`f, `#9ad8ff`) — Flat green 3-tier branching tree swaying gently under the kawaii sun and single drifting cloud; a cute grounded cream-white bunny peeks out beside the trunk, hops playfully, and tucks back in.
2. → **SeasonBridge** (`0.6s` / `18`f) — Sky warms toward apricot and leaves begin shifting toward fall tones with continuous branch sway.
3. **Autumn** (`2.5s` × `1` = `2.5s` / `75`f, `#fcd9b6`) — All ~100 individual almond leaves finish turning warm crimson, orange, and gold while 3 early leaves drift down.
4. → **SeasonBridge** (`0.5s` / `15`f) — Sky cools toward lavender-grey, cloud shifts into a breezy puff expression, and gusts pick up.
5. **LeafFall** (`3.5s` × `1` = `3.5s` / `105`f, `#dcd1e0`) — Stronger gusts sway the 3-tier branches as every individual almond leaf gradually detaches from its twig and blows off-screen right until the branching skeleton stands bare.
6. → **SeasonBridge** (`0.6s` / `18`f) — Sky cools to soft winter blue and the sun tucks slightly lower with cozy closed eyes.
7. **Winter** (`3.5s` × `1` = `3.5s` / `105`f, `#cbe1f2`) — Bare branching tree sways gently as snowflakes fall and accumulate in flat white snow caps on the branches and hill; a flat grounded scarf-wearing kawaii snowman pops out of the snow with an `:out_back` bounce.
8. → **SeasonBridge** (`0.6s` / `18`f) — Smiling sun brightens back up as early spring thaw begins.
9. **SpringThaw** (`3.0s` × `1` = `3.0s` / `90`f, `#b6e4f8`) — Snow melts off the branches and hill (snowman melts into a fading blue puddle) to uncover fresh green grass, and a cute flat mint-green kawaii snake slithers left-to-right across the hill.
10. → **SeasonBridge** (`0.6s` / `18`f) — Sky brightens to spring blue as fresh grass settles.
11. **Spring** (`3.5s` × `1` = `3.5s` / `105`f, `#a0e4ff`) — All ~100 individual bright green leaves bud back along the 3-tier twigs, followed by 7 bright flat smiling flowers popping up from the ground and waving happily.
12. → **SeasonBridge** (`0.7s` / `21`f) — Flowers tuck smoothly down and fresh spring greens deepen seamlessly into summer foliage to close the mega-loop.

## Build Plan & Verification
- **Module namespace & file layout**:
  - Namespace: `FourSeasonsTree`
  - Shared flat world & branching: `sequences/02-four-seasons-tree/tree_world.rb`
  - Scenes: `sequences/02-four-seasons-tree/scenes/{summer,autumn,leaf_fall,winter,spring_thaw,spring}.rb`
  - Custom transition: `sequences/02-four-seasons-tree/transitions/season_bridge.rb` (`FourSeasonsTree::SeasonBridge`)
- **Visual QA checkpoints**:
  - Poster SVG: `exports/sequences/02-four-seasons-tree/preview.svg` (`poster: { scene: :summer, t: 0.45 }`)
  - Timeline HTML (`exports/sequences/02-four-seasons-tree/preview.html`): verified across all 6 scenes and all 6 bridge midpoints

## Export Targets
- [x] Timeline HTML preview & gallery player (`bin/export 02-four-seasons-tree --force`)
- [x] Gallery poster SVG (`exports/sequences/02-four-seasons-tree/preview.svg`)
- [x] Rendered MP4 video (`bin/render-sequence 02-four-seasons-tree --force`)

## Notes & Iterations
- Spec created via `sequence-grill`.
- Style-lock pass: switched from outlined/shaded circle-canopy storybook style to pure flat 2D lineless shapes, 3-tier branching, small individual almond leaves, single hill, one cloud, and a grounded flat bunny.
- v1: Pure flat 2D lineless 6-season Reel (`23.1s` / `693` frames) with 3-tier branching, ~100 individual almond leaves, grounded flat bunny, snowman, snake, waving flowers, browser visual QA across all scenes/bridges, and `1080×1920` MP4 render.
