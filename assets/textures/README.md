# Curated CC0 Seamless Textures

20 seamless, tileable 1K-JPG textures from **Poly Haven**, **ambientCG**, and **TextureCan** (all **CC0 1.0 Universal / Public Domain**).

- Top-level `*.jpg` files are the recommended primary maps for immediate use.
- Full extracted PBR map packs (Color/Diffuse, Roughness, Displacement, AO, Normal) are preserved in `raw/`.

---

## Quick Prep & SVG Tinting Guide

### `soft-light` / `overlay` (Grayscale Relief & Grain Maps)
- **Best for:** `Displacement`, `Roughness`, or `Height` maps when tinting any arbitrary vector color.
- **Prep tip:** Center the grayscale map's mean luminance near `#808080` (50% gray) using ImageMagick or `vips`:
  ```sh
  # Example with ImageMagick: normalize & shift mean toward 50% gray
  magick input_disp.jpg -colorspace Gray -auto-level -evaluate Multiply 0.6 -evaluate Add 20% output_softlight.jpg
  ```
- **Why:** Applying a 50%-gray-centered texture with `mix-blend-mode: soft-light` or `overlay` adds tactile micro-contrast without shifting the underlying SVG fill's brightness.

### `multiply` (Neutral-White & AO Maps)
- **Best for:** `AmbientOcclusion` (`ao`) or neutral-white `Color` / `Diffuse` maps (`Plaster004`, `Porcelain002`, `Snow 02`, `Paper006`).
- **Prep tip:** Normalize highlights so the brightest pixels sit at `#FFFFFF`:
  ```sh
  magick input_ao.jpg -colorspace Gray -level 10%,95% output_multiply.jpg
  ```
- **Why:** Pure white (`#FFFFFF`) is a no-op under `multiply`, preserving full color saturation on bright vector fills while darkening crevices and fibers.

---

## Texture Catalog

### 1. Clay & Ceramics
| File | Source | Selected Map | Recommended Blend Mode & Notes |
| --- | --- | --- | --- |
| `clay-plaster.jpg` | [Poly Haven (`clay_plaster`)](https://polyhaven.com/a/clay_plaster) | Diffuse (`diff`) | Full-color warm earthen clay; use `raw/clay_plaster/` Displacement/Roughness with `soft-light`/`overlay` for arbitrary tinting. |
| `terracotta-raw.jpg` | [TextureCan (`582`)](https://www.texturecan.com/details/582/) | Color (`color`) | Full-color unglazed terracotta; use `raw/terracotta-raw/` Roughness/Height for tintable matte clay grain. |
| `ceramic-porcelain.jpg` | [ambientCG (`Porcelain002`)](https://ambientcg.com/view?id=Porcelain002) | Color (`Color`) | Neutral off-white ceramic—tints cleanly via `multiply`; use `Roughness` in `raw/Porcelain002/` for glazed/unglazed variation via `soft-light`. |

### 2. Snow & Frost
| File | Source | Selected Map | Recommended Blend Mode & Notes |
| --- | --- | --- | --- |
| `snow-powder.jpg` | [Poly Haven (`snow_02`)](https://polyhaven.com/a/snow_02) | Diffuse (`diff`) | Full-color powdery snow or pastel tinting via `multiply`; use `Displacement`/`AO` in `raw/snow_02/` for neutral relief over any hue. |
| `frost-snow-ice.jpg` | [TextureCan (`18`)](https://www.texturecan.com/details/18/) | Roughness (`roughness`) | Crisp frost-crystal grain via `overlay`/`soft-light`; use `Color` in `raw/frost-snow-ice/` for full-color icy snow. |
| `ice-crystal.jpg` | [ambientCG (`Ice004`)](https://ambientcg.com/view?id=Ice004) | Roughness (`Roughness`) | Tintable frost veins and ice grain via `soft-light`/`overlay`; use `Color` in `raw/Ice004/` for cool full-color ice. |

### 3. Fabric & Craft
| File | Source | Selected Map | Recommended Blend Mode & Notes |
| --- | --- | --- | --- |
| `wool-felt.jpg` | [Poly Haven (`caban`)](https://polyhaven.com/a/caban) | Displacement (`disp`) | Grayscale map for tinting to any color via `soft-light`/`overlay` (the Diffuse map in `raw/caban/` is bright orange). |
| `linen-woven.jpg` | [Poly Haven (`rough_linen`)](https://polyhaven.com/a/rough_linen) | Displacement (`disp`) | Tintable woven canvas over any vector color; use `Diffuse` in `raw/rough_linen/` for full-color indigo/blue linen. |
| `denim-twill.jpg` | [Poly Haven (`denim_fabric_03`)](https://polyhaven.com/a/denim_fabric_03) | Diffuse (`diff`) | Full-color light-blue denim; use `Displacement`/`Roughness` in `raw/denim_fabric_03/` for tintable diagonal twill. |
| `knit-yarn.jpg` | [TextureCan (`400`)](https://www.texturecan.com/details/400/) | AmbientOcclusion (`ao`) | Crisp, tintable knit structure via `multiply`/`soft-light`; use `Color` in `raw/knit-yarn/` for full-color yarn. |

### 4. Stone & Mineral
| File | Source | Selected Map | Recommended Blend Mode & Notes |
| --- | --- | --- | --- |
| `plaster-matte.jpg` | [ambientCG (`Plaster004`)](https://ambientcg.com/view?id=Plaster004) | Color (`Color`) | Neutral white—ready for direct `multiply` tinting; use `Displacement` in `raw/Plaster004/` for stronger relief via `soft-light`. |
| `terrazzo-speckled.jpg` | [ambientCG (`Terrazzo001`)](https://ambientcg.com/view?id=Terrazzo001) | Color (`Color`) | Full-color terrazzo or pastel tinting via `multiply`; use `Roughness` in `raw/Terrazzo001/` for subtle speckled mineral contrast. |
| `marble-veined.jpg` | [ambientCG (`Marble008`)](https://ambientcg.com/view?id=Marble008) | Color (`Color`) | Full-color warm-ivory marble or `multiply` tinting over light hues; use `Roughness` in `raw/Marble008/` for subtle veined sheen. |

### 5. Natural & Tactile
| File | Source | Selected Map | Recommended Blend Mode & Notes |
| --- | --- | --- | --- |
| `cork-fine.jpg` | [ambientCG (`Cork002`)](https://ambientcg.com/view?id=Cork002) | Color (`Color`) | Full-color pressed cork; use `Displacement`/`Roughness` in `raw/Cork002/` for tintable porous grain. |
| `wood-oak-grain.jpg` | [Poly Haven (`oak_veneer_03`)](https://polyhaven.com/a/oak_veneer_03) | Diffuse (`diff`) | Full-color natural oak or wood-stain tinting via `multiply`; use `Roughness`/`Displacement` in `raw/oak_veneer_03/` for neutral grain overlay. |
| `leather-pebbled.jpg` | [ambientCG (`Leather028`)](https://ambientcg.com/view?id=Leather028) | Displacement (`Displacement`) | Tintable leather grain via `soft-light`/`overlay`; use `Color` in `raw/Leather028/` for full-color brown leather. |
| `sponge-porous.jpg` | [TextureCan (`168`)](https://www.texturecan.com/details/168/) | AmbientOcclusion (`ao`) | High-contrast tintable sponge pores via `multiply`/`soft-light`; use `Color` in `raw/sponge-porous/` for full-color sponge. |

### 6. Paper & Print
| File | Source | Selected Map | Recommended Blend Mode & Notes |
| --- | --- | --- | --- |
| `paper-drawing-coarse.jpg` | [TextureCan (`70`)](https://www.texturecan.com/details/70/) | BaseColor (`basecolor`) | Subtle off-white paper via `multiply`; use `Height`/`Displacement` in `raw/paper-drawing-coarse/` for tintable paper tooth via `soft-light`. |
| `paper-handmade-beige.jpg` | [ambientCG (`Paper006`)](https://ambientcg.com/view?id=Paper006) | Color (`Color`) | Full-color warm stock or `multiply` tinting; use `Roughness` in `raw/Paper006/` for neutral speckled grain via `soft-light`. |
| `paper-kraft-fibrous.jpg` | [ambientCG (`Paper004`)](https://ambientcg.com/view?id=Paper004) | Color (`Color`) | Full-color kraft stock; use `Displacement`/`Roughness` in `raw/Paper004/` for neutral fibrous paper grain over any vector fill. |

### 7. Batch 2 Additions (`textures-2`)
| File | Recommended Blend Mode & Notes |
| --- | --- |
| `cardboard-fluted.jpg` | Full-color corrugated craft cardboard (`normal`) or tinted via `soft-light`. |
| `clay-raw-sculpt.jpg` | Grayscale sculptural clay relief—tints cleanly to any hue via `soft-light`/`overlay`. |
| `concrete-smooth.jpg` | Smooth mineral concrete—tints cleanly via `multiply` or `soft-light`. |
| `foil-crumpled.jpg` | Grayscale crinkled metallic foil—pairs great with gold/silver/holo hues via `hard-light`/`overlay`. |
| `moss-botanical.jpg` | Full-color lush botanical moss (`normal`) or deeper forest/olive greens via `soft-light`. |
| `wicker-woven.jpg` | Grayscale basket weave—tints cleanly to rattan/straw/painted wicker via `soft-light`/`multiply`. |
