# Audio Input Picker, Live Meters & Silent Testing Panel

- **Status**: Proposed
- **Scope**: Tooling Enhancement (pairs with [Parameter Playground](./parameter-playground.md) or standalone dev wrapper)
- **Unlocks**: Faster, quieter authoring and calibration of `:mic` and `:music` audio-reactive sketches

## Goal & Motivation

`asobi` includes built-in Web Audio analysis (`on_beat`, `by(:mic, :low / :mid / :high / :pitch)`, `by(:music, ...)`), but the stock player always selects the OS default audio input, shows no visual signal levels, and requires playing real audio out loud just to verify motion ranges.

Using `AsobiPlayer._internals` (`sound()`, `connect(from, audioNode)`, and `feed(from, values)`), we can add an audio inspection and simulation panel to local studio tooling without touching `asobi` internals.

---

## Proposed Capabilities

1. **Audio Input Device Selector**:
   - Enumerate devices via `navigator.mediaDevices.enumerateDevices()` and route the selected input (`AudioContext#createMediaStreamSource`) into `AsobiPlayer._internals.connect("mic", sourceNode)`.
   - Makes switching between built-in mic, USB audio interfaces, and macOS virtual loopback buses (e.g., BlackHole from Ableton/Spotify/synths) one click in the browser.
2. **Real-Time Telemetry Meters**:
   - Live horizontal/vertical bars reading `AsobiPlayer._internals.sound()` for `volume`, `low` (20–250 Hz), `mid` (250–2000 Hz), `high` (2000–12000 Hz), `pitch` (80–4000 Hz), and a `beat` flash indicator.
3. **Drag-and-Drop Track Tester**:
   - Temporarily drop any local `.mp3`/`.wav` onto the stage to test `:music`-reactive animations before committing a track file or `play "..."` call into `sketches/<slug>/`.
4. **Silent Test Signal Generator**:
   - Manual **Pulse Beat** button, tap-tempo auto-beat generator, and simulated `low`/`mid`/`high`/`pitch` faders backed by `AsobiPlayer._internals.feed("mic", ...)` so audio-reactive sketches can be tuned silently at night or on headphones.

---

## Guardrails & Compatibility

- Dev-only wrapper UI; exported `.svg` and `.html` files produced by `bin/export` and `bin/build-site` remain completely untouched.
- Rely strictly on `AsobiPlayer._internals` public test/hook surface (`sound`, `connect`, `feed`), pinning expectations in tests if `asobi` upgrades past `0.2.1`.
