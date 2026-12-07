# Fast MP4 Rasterization (`resvg` & Static Grain Overlay)

- **Status**: Proposed
- **Scope**: Rendering Pipeline & Cloud Infra (`lib/studio/loop_renderer.rb`, `lib/studio/sequence/video_renderer.rb`, `lib/studio/sequence/chrome_rasterizer.mjs`, `infra/docker/Dockerfile.build`)
- **Unlocks**: ~10×–30× faster local & Cloud Run MP4 renders (especially for 30s / 900-frame sketches and `grain: true` pieces), drastically lower Cloud Run CPU cost, and sub-10-second single-sketch turnarounds

## Goal & Motivation

Cloud Run MP4 pre-rendering (`asobi-render-job`) and local `bin/render-loop` / `bin/render-sequence` currently step every SVG frame through Headless Chrome (`chrome_rasterizer.mjs`) via CDP. While normal 4–12s vector sketches complete in ~15–60s, heavy 30s (900-frame) sketches with `feTurbulence` grain and glow filters (`03-rgb-grid-drift`, `04-rgb-grid-drift-story`, `06-verdant-dot-wave-reel`) hit ~2.25 fps (~3–15 minutes per piece locally and >15 minutes on Cloud Run CPU).

---

## Measured Bottlenecks

1. **Headless Chrome per-frame roundtrip & PNG readback**:
   - Every frame pays: JSON over CDP WebSocket → `innerHTML` DOM parse → `requestAnimationFrame` wait → compositor paint → PNG encode in Chrome → base64 encode → WebSocket transfer → base64 decode → PNG decode in `ffmpeg`.
   - Even with Metal/GPU enabled on macOS, an 8-second benchmark on `06-verdant-dot-wave-reel` (`1080×1920`) measured identical throughput (`18 frames / 8s = 2.25 fps`) across `--disable-gpu`, default GPU, and explicit Metal, confirming that the CDP/PNG/rAF pipeline — not just software rasterization — caps throughput.
2. **Redundant `feTurbulence` grain per frame**:
   - `asobi` sketches with `grain: true` emit a static `feTurbulence` (`seed="7"`) `<rect>` that covers up to 3× the `viewBox` (e.g., `3240×5760` effective pixels on 4× reel stages).
   - That identical noise texture is currently recomputed from scratch on all 330–900 frames instead of once per piece.
3. **Single-sketch serial bottleneck**:
   - `CONCURRENCY=2` in `render_loops.mjs` parallelizes *across* pieces, so a push with 1 new sketch uses only 1 rasterizer process while extra vCPUs sit mostly idle.

---

## Proposed Speedups

### 1. Replace Headless Chrome with `resvg` + Raw RGBA Pipe (Primary Win: ~10×–30× faster)
- **What**: Use [`resvg`](https://github.com/linebender/resvg) (static Rust CLI binary or `@resvg/resvg-js` inside Node) to rasterize each SVG frame directly to **raw RGBA** (`-f rawvideo -pix_fmt rgba -s WxH`) piped straight into `ffmpeg`.
- **Why**: Eliminates the browser process, DOM parsing, `rAF` waits, PNG compression/decompression, and base64 WebSocket serialization. `resvg` supports `<clipPath>`, `<mask>`, gradients, `mix-blend-mode`, `feGaussianBlur`, `feColorMatrix`, `feMerge`, and `feTurbulence`, uses ~50 MB RAM instead of 500+ MB per Chrome instance, and scales cleanly across all CPU cores.
- **Fallback**: Keep `chrome_rasterizer.mjs` available behind an env flag (`ASOBI_RASTERIZER=chrome`) or per-piece opt-out if any future piece relies on browser-only CSS/HTML features.

### 2. Composite Static Film Grain Once in `ffmpeg` (~5×–10× faster on `grain: true` pieces)
- **What**: Strip the static grain `<rect>`/`<filter>` from per-frame SVG fragments (or pass `grain: false` during frame evaluation), rasterize the grain layer **once** into a single transparent `grain.png`, and overlay it in `ffmpeg` during the final MP4 encode (`-i grain.png -filter_complex "overlay=0:0:shortest=1"`).
- **Why**: Visually identical output (same deterministic `seed="7"` noise), works with **both** `resvg` and Chrome, and removes the single heaviest SVG filter from every frame.

### 3. Intra-Sketch Frame Chunking Across CPU Cores (2×–4× faster on single-sketch pushes)
- **What**: Partition a single sketch's frame list into N chunks (e.g., 4 workers × ~75 frames on 4–8 vCPUs), rasterize chunks in parallel to temp `.mkv` files, and stitch them with `ffmpeg -f concat` before the final 2× H.264 pass.
- **Why**: Keeps all Cloud Run vCPUs saturated even when a `push` to `main` only adds or updates 1 sketch.

### 4. Chrome Dead-Time Trimming (If Staying on Chrome)
- Remove the double-`rAF` / 50ms timeout wait in `chrome_rasterizer.mjs` `window.__setFrame` (synchronous layout + `Page.captureScreenshot` already flushes paint, saving ~30–50ms/frame = ~30–45s on 900-frame sketches).
- Optionally evaluate `format: "webp"` in `Page.captureScreenshot` if faster than PNG encode/decode in the Chrome → `ffmpeg` pipe.

### 5. Cloud Run Sizing (Optional)
- Bump `asobi-render-job` from `4 vCPU / 4Gi` to `8 vCPU / 8Gi` once intra-sketch chunking or `resvg` parallelism is in place (same approximate cost per render since wall-clock time halves, with twice the headroom for heavy sketches).

---

## Phased Rollout

1. **Phase 1 (Zero new dependencies)**: Separate static `grain.png` overlay in `LoopRenderer` / `VideoRenderer` + `ffmpeg` overlay filter; verify pixel parity against current Chrome output on `06-verdant-dot-wave-reel` and `01-solar-greenhouse`.
2. **Phase 2 (`resvg` rasterizer)**: Bundle static `resvg` CLI in `Dockerfile.build` (and optionally Homebrew/npm locally), implement `resvg_rasterizer.mjs` streaming raw RGBA to `ffmpeg` across worker threads/chunks, and validate visual parity across all 23 gallery loops before switching the default from Chrome.
3. **Phase 3 (Infra tuning)**: Add intra-sketch chunking and tune `asobi-render-job` vCPU/RAM in `infra/deploy/terraform/cloud_run.tf`.

## Guardrails

- **Do not add native-extension Ruby gems** to `Gemfile` (`resvg` runs as a standalone binary or optional Node module invoked from `LoopRenderer` / `VideoRenderer`, keeping `bundle install` portable).
- **Preserve deterministic frame stepping**: Never switch to wall-clock screen recording; every frame must remain deterministically stepped for seamless 2× loops.
- **Keep Chrome fallback intact** via `ASOBI_RASTERIZER=chrome` until `resvg` parity is verified across gradients, glows, and masks.
