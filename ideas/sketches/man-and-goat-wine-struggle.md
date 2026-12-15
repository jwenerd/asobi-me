# Man & Goat Wine Struggle

- **Kind**: Sketch
- **Status**: Needs Technical Unlock
- **Concept**: Standalone
- **Technical Dependencies**: [SVG Asset Loader & Cutout Rigging (Studio::Svg)](../technical/svg-asset-loader.md) — imports the exact woodcut `<path>` data, auto-crops the oversized viewBox margin, and supports cutout puppet rigging
- **Source Asset**: [man-goat.svg](../assets/man-goat.svg)

## Vision & Scene

A short, seamless monochrome Victorian woodcut loop preserving the exact engraving linework from [man-goat.svg](../assets/man-goat.svg) (with its large empty viewBox margin cropped out).

A top-hatted gentleman in a striped tailcoat braces a rearing goat by the horns while both wrestle over a comically oversized tilted wine goblet wedged between their feet. The goat hooks one front hoof onto the goblet's rim and paws the air with the other, making it unmistakably clear that the struggle is a tug-of-war over the wine.

## Motion & Reactivity Ideas

- **Short seamless loop**: ~4–6 second pure looping vignette at 30 fps (non-interactive), layered with subtle `10 fps` woodcut print-boil (`Studio::Ease.stepped_state`) and paper grain so the ink feels alive.
- **Struggle physics**:
  - Asymmetric push–pull rocking stalemate with a tiny, high-frequency strain tremble at the peak of each shove.
  - Man's secondary physics: top hat bobs and tilts on hard shoves, cane dips behind his head, coattails flare back, and his dangling pocket-watch fob swings like a delayed pendulum.
  - Goat's secondary physics: short stubborn headbutt jabs, bobbing beard, furiously twitching tufted tail, and hind hooves digging into the ground hatching.
  - Monochrome engraving cues: brief calligraphic tension ticks popping around the locked hands-and-horns, plus 1–2 tiny black sweat flicks off the man's brow at max strain.
- **Goat-after-the-wine cues**:
  - The oversized goblet pivots and seesaws on its tilted foot—tipping toward the goat on each rim tug, then rocking back toward the man when he braces and shoves.
  - The goat's hooked front hoof repeatedly tugs the goblet lip while its bent mid-air front hoof paws eagerly toward the cup, and its muzzle dips toward the wine whenever it gains an inch.
  - Gravity-leveled hatched wine visibly sloshes back and forth inside the bowl, flinging a few monochrome ink droplets out of the rim on peak tugs (optionally paired with delicate drifting aroma squiggles rising from the cup straight toward the goat's nose).

## Visual Notes

- **Palette Direction**: Strict monochrome woodcut — black ink (`#111111` / `#000000`) on warm cream/paper (`Palettes.bg(:paper)` or `#ffffff`) with subtle `grain: true`; zero extra colors.
- **Format Candidates**: `:square` (`[360, 360]`) primary (matches the near-square cropped engraving), `:reel` (`[270, 480]`) optional.

## v1 Fallback (Optional Today-Ready Scope)

A self-contained `v1` can be built today without waiting for `Studio::Svg` by parsing `man-goat.svg`'s `<path d="...">` directly into `Asobi::Path.new(commands:, fill_rule: :nonzero)` inside `sketch.rb` (or pre-slicing the SVG into 6–8 lightweight part SVGs) and animating rigid-body cutouts with `clipped_by` plus procedural monochrome wine-slosh and effort-tick overlays.
