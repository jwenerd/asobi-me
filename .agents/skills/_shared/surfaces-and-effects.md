# Surfaces, Materials & Canvas Effects

## Creative Restraint
- Clean vector is default; never add surfaces just for richness.
- Pitch optionally only when subject/mood warrants a physical medium (never a rote grill question).
- Max 1 `canvas_effect:`; apply `Studio::Materials` selectively to hero surfaces.

## `Studio::Effects` (Whole-Canvas Mediums)
Wire `canvas_effect: :preset` or `Studio::Effects.<family>(**opts)` on `Studio.sketch`/`stage` or `Studio::Sequence.define` (sequence-wide):
- `paper` (`:paper, :aged_paper, :crumpled_paper, :newsprint`) — `stock:` (:cream|:parchment|:newsprint), `discoloration:`, `crumple:`, `grain:`, `boil:` | editorial, botanical, herbarium, zines, sketchbook
- `crt` (`:crt, :crt_amber, :crt_green, :crt_pvm`) — `phosphor:` (:rgb|:amber|:green), `scanlines:`, `bloom:`, `chromatic:`, `hum_bar:`, `flicker:`, `vignette:` | terminals, arcade, lo-fi synth/space, oscilloscopes
- `canvas` (`:canvas, :linen_canvas, :raw_canvas, :easel_canvas`) — `fabric:` (:gesso|:linen|:raw), `weave:`, `thread_scale:`, `tooth:`, `frame:` (:stretcher|:easel), `aging:` | painterly landscapes, fine art
- `risograph` (`:risograph, :riso_zine, :screenprint`) — `misregistration:`, `grain:`, `ink_bleed:`, `stock:` (:cream|:newsprint|:bright), `paper_aging:`, `boil:` | bold posters, indie zines, spot-color loops
- `lenticular` (`:lenticular, :prismatic_sheet, :lenticular_card, :holo_foil`) — `pitch:`, `parallax:`, `dispersion:`, `rib_sheen:`, `tilt:`, `orientation:`, `substrate:` (:none|:dark_foil) | collectibles, optical/holo motion
- `cross_stitch` (`:cross_stitch, :linen_aida, :fine_needlepoint, :midnight_sampler`) — `fabric:` (:ivory|:linen|:ecru|:navy), `pitch:`, `relief:`, `weave:`, `aging:`, `boil:` | folk craft, pixel samplers, cozy motifs
- `watercolor` (`:watercolor, :wet_on_wet, :hot_press_wash, :sumi_wash`) — `stock:` (:cold_press|:rough|:hot_press|:washi), `pooling:`, `bloom:`, `granulation:`, `tooth:`, `aging:`, `boil:` | washes, sumi/ink, flora

## `Studio::Materials` / `Studio::Fills` (Per-Shape & Per-Group, Safe Per Scene)
Wire `stage.circle(..., fill: mat)`, `art.with_material(mat)`, `stage.with_material(mat) { |g| ... }`.
Constructors: `clay`, `snow`, `terrazzo`, `halftone`, `felt`, `texture(src, **opts)` (`image`).
Knobs: `space:` (:object|:world), `edge_roughness:`, `boil_fps:`, `lighting:`, `stroke_mode:` (:separate|:unified), `desaturate:`, `blend:`.

## `Studio::Textures` (26 CC0 Textures in `assets/textures/`)
Short aliases (`:felt, :clay, :oak, :foil, :paper_kraft`) resolve via `Studio::Textures.resolve`:
- **Paper/Board**: `paper_drawing_coarse, paper_handmade_beige, paper_kraft_fibrous, cardboard_fluted`
- **Clay/Stone**: `clay_plaster, clay_raw_sculpt, plaster_matte, terracotta_raw, ceramic_porcelain, concrete_smooth, marble_veined, terrazzo_speckled`
- **Craft**: `wool_felt, linen_woven, denim_twill, knit_yarn, leather_pebbled, wicker_woven`
- **Natural**: `wood_oak_grain, cork_fine, moss_botanical, sponge_porous`
- **Cold/Metal**: `snow_powder, frost_snow_ice, ice_crystal, foil_crumpled`

Defaults/blend refs: `lib/studio/effects.rb`, `lib/studio/materials.rb`, `assets/textures/README.md`.
