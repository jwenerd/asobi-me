# frozen_string_literal: true

module Studio
  # Pure easing curves, numeric helpers, loop-safe periodic envelopes, and attack/decay pulses.
  module Ease
    TAU = 2.0 * Math::PI

    # Named easing curves accepted by `Ease.apply` and built-in transitions.
    CURVES = %i[
      linear smoothstep smootherstep in_out_sine in_cubic out_cubic in_out_cubic
      in_out_quint out_back in_back
    ].freeze

    module_function

    def clamp(value, min = 0.0, max = 1.0)
      v = Float(value)
      return Float(min) if v < min
      return Float(max) if v > max

      v
    end

    def lerp(a, b, u)
      fa = Float(a)
      fb = Float(b)
      fa + (fb - fa) * Float(u)
    end

    # Shortest-arc signed angular interpolation in degrees (wraps cleanly across `±180°` / `0°..360°`).
    def lerp_angle(deg_a, deg_b, u)
      da = Float(deg_a)
      db = Float(deg_b)
      diff = ((db - da + 180.0) % 360.0) - 180.0
      da + diff * Float(u)
    end

    # Linearly remaps `value` from `[in_min, in_max]` into `[out_min, out_max]`.
    # Guards against zero-width input spans and clamps `u` to `[0, 1]` by default.
    def remap(value, in_min, in_max, out_min = 0.0, out_max = 1.0, clamp_result: true)
      span = Float(in_max - in_min)
      u = span.abs < 1e-12 ? 0.0 : (Float(value) - Float(in_min)) / span
      u = clamp(u) if clamp_result
      lerp(out_min, out_max, u)
    end

    def linear(u)
      clamp(u)
    end

    def smoothstep(u)
      c = clamp(u)
      c * c * (3.0 - 2.0 * c)
    end

    def smootherstep(u)
      c = clamp(u)
      c * c * c * (c * (c * 6.0 - 15.0) + 10.0)
    end

    def in_out_sine(u)
      c = clamp(u)
      0.5 * (1.0 - Math.cos(Math::PI * c))
    end

    def in_cubic(u)
      c = clamp(u)
      c * c * c
    end

    def out_cubic(u)
      c = 1.0 - clamp(u)
      1.0 - c * c * c
    end

    def in_out_cubic(u)
      c = clamp(u)
      if c < 0.5
        4.0 * c * c * c
      else
        1.0 - ((-2.0 * c + 2.0)**3) / 2.0
      end
    end

    def in_out_quint(u)
      c = clamp(u)
      if c < 0.5
        16.0 * (c**5)
      else
        1.0 - ((-2.0 * c + 2.0)**5) / 2.0
      end
    end

    # Cubic ease-out with intentional overshoot past `1.0` before settling.
    def out_back(u, overshoot: 1.70158)
      c = clamp(u) - 1.0
      1.0 + (overshoot + 1.0) * (c**3) + overshoot * (c**2)
    end

    # Cubic ease-in with intentional anticipation dip below `0.0` before advancing.
    def in_back(u, overshoot: 1.70158)
      c = clamp(u)
      (overshoot + 1.0) * (c**3) - overshoot * (c**2)
    end

    # Shortest signed circular distance from `center` to `t` on `[0, 1)`, returning `[-0.5, 0.5]`.
    def wrapped_delta(t, center)
      d = (Float(t) - Float(center)) % 1.0
      d -= 1.0 if d > 0.5
      d
    end

    # Seam-safe asymmetric raised-cosine pulse peaking at `1.0` when `t == center`,
    # rising over `rise` and decaying over `fall` across the `t = 0 / 1` loop boundary.
    def periodic_pulse(t, center, rise, fall)
      d = wrapped_delta(t, center)
      u = d < 0.0 ? 1.0 + d / Float(rise) : 1.0 - d / Float(fall)
      return 0.0 if u <= 0.0

      in_out_sine(u)
    end

    # Trapezoidal rise-hold-fall envelope (`0 -> 1 -> 0`) over `sec` starting at `start_s`.
    def window(sec, start_s:, in_s:, hold_s: 0.0, out_s: in_s, ease_in: :smootherstep, ease_out: ease_in)
      t_sec = Float(sec)
      t_start = Float(start_s)
      d_in = Float(in_s)
      d_hold = Float(hold_s)
      d_out = Float(out_s)
      if d_in.negative? || d_hold.negative? || d_out.negative?
        raise ArgumentError, "window durations must be non-negative"
      end

      t_hold_start = t_start + d_in
      t_out_start = t_hold_start + d_hold
      t_end = t_out_start + d_out

      return 0.0 if t_sec < t_start || t_sec >= t_end
      return apply(ease_in, (t_sec - t_start) / d_in) if t_sec < t_hold_start
      return 1.0 if t_sec <= t_out_start

      1.0 - apply(ease_out, (t_sec - t_out_start) / d_out)
    end

    # Quantizes normalized time `t` in `[0, 1)` into an integer frame index in `0...total_frames`.
    def frame_index(t, total_frames)
      total = Integer(total_frames)
      raise ArgumentError, "total_frames must be positive" unless total.positive?

      (Float(t) * total).floor % total
    end

    # Quantizes `t` into discrete stepped indices changing every `hold_frames` (optionally modulo `states`).
    def stepped_state(t, total_frames:, hold_frames: 1, states: nil)
      hold = Integer(hold_frames)
      raise ArgumentError, "hold_frames must be positive" unless hold.positive?

      idx = frame_index(t, total_frames) / hold
      return idx if states.nil?

      count = Integer(states)
      raise ArgumentError, "states must be positive" unless count.positive?

      idx % count
    end

    # Non-looping fast-attack / smooth-decay envelope (`0 -> 1 -> 0` over `progress` in `0..1`).
    def attack_decay(progress, peak_at: 0.20, decay_power: 1.4)
      peak = Float(peak_at)
      raise ArgumentError, "peak_at must be strictly between 0.0 and 1.0" unless peak > 0.0 && peak < 1.0

      prog = Float(progress)
      return 0.0 if prog <= 0.0 || prog >= 1.0

      if prog < peak
        smoothstep(prog / peak)
      else
        tail = (prog - peak) / (1.0 - peak)
        (1.0 - smoothstep(tail))**Float(decay_power)
      end
    end

    # Evaluates a named curve from `CURVES` (defaults nil to `:linear`).
    def apply(name, u)
      sym = (name || :linear).to_sym
      raise ArgumentError, "Unknown ease curve: #{name.inspect}" unless CURVES.include?(sym)

      public_send(sym, u)
    end

    # --- Backwards-compatible delegators to `Studio::Color` ----------------
    def hex_to_rgb(hex)
      Color.hex_to_rgb(hex)
    end

    def rgb_to_hex(r, g, b)
      Color.rgb_to_hex(r, g, b)
    end

    def srgb_to_linear(channel)
      Color.srgb_to_linear(channel)
    end

    def linear_to_srgb(channel)
      Color.linear_to_srgb(channel)
    end

    def rgb_to_oklab(rgb)
      Color.rgb_to_oklab(rgb)
    end

    def oklab_to_rgb(lab)
      Color.oklab_to_rgb(lab)
    end

    def lerp_color(hex_a, hex_b, u)
      Color.lerp(hex_a, hex_b, u, space: :oklab)
    end
  end
end
