# 06 — Verdant Dot Wave (Instagram Reel 9:16)

- **Slug**: `06-verdant-dot-wave-reel`
- **Collections**: Geometric & Fields
- **Created**: 2026-11-29
- **Status**: Active Live Session

## Concept
Vertical **9:16** Instagram Reel variation of [05-verdant-dot-wave](../05-verdant-dot-wave/SPEC.md). An `11 × 19` grid of small solid forest-green circles gently jittering side by side on a deep pine-black canvas, with a quicker **3-second** hold before the curved warm-gold color wave sweeps across and rolls back to forest green in a seamless 11-second loop.

## Visual Direction
- **Palette**: Forest green (`#3f9c62`) sweeping to matching warm sunlit gold (`#d6ab56`)
- **Background**: Deep pine-black (`#080c0a`)
- **Canvas / Paper**: `[270, 480]` (exact `9:16` vertical portrait — scales 4× cleanly to `1080 × 1920` for Instagram Reel)
- **Texture / Effects**: Subtle film grain (`grain: true`), slight radius breath along the passing wave crest

## Motion / Object-to-Art Design
- **Core primitives**: `circle`, `colored`, `move`, `animate`
- **Grid layout**: `11 × 19` (209 small solid circles, `DOT_RADIUS = 3.2`, `SPACING = 20.5`, spanning `205 × 369` with uniform ~11.8% breathing margin)
- **Motion / Loop duration**: `every: 11` seconds seamless loop
  - **Side-by-side jitter**: Deterministic per-dot integer harmonic sums (`fx1`, `fx2`, `fy1`) scaled for the 11s loop so the drift stays calm and unhurried
  - **0s – 3s**: Solid forest green hold
  - **3s – 6.5s**: Curved left-to-right color wave sweeps to warm sunlit gold
  - **6.5s – 7.5s**: Brief settle in warm gold
  - **7.5s – 11s**: Rolling color wave sweeps back to solid forest green

## Export Targets & Instagram Reel Upload
- [x] Standalone looping HTML (`bin/export 06-verdant-dot-wave-reel`)
- [ ] Static SVG keyframe (`bin/export 06-verdant-dot-wave-reel --at 4.75`)
- [ ] Instagram Reel MP4 (`1080 × 1920`, H.264 `yuv420p`):
  1. Press **`R`** in the live browser preview to record a `.webm` clip.
  2. Convert & upscale cleanly to `1080 × 1920` MP4:
     ```sh
     ffmpeg -y -i recording.webm -vf "scale=1080:1920:flags=lanczos" -c:v libx264 -pix_fmt yuv420p -crf 18 -movflags +faststart exports/video/verdant-dot-wave-reel.mp4
     ```

## Notes & Iterations
- Branched from `05-verdant-dot-wave` with exact `9:16` vertical framing (`[270, 480]`) and a snappier `3s` initial green hold (`11s` total loop).
