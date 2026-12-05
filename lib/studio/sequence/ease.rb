# frozen_string_literal: true

module Studio
  class Sequence
    # Pure easing curves, numeric helpers, and perceptual OKLab color blending.
    module Ease
      TAU = 2.0 * Math::PI

      module_function

      def clamp(value, min = 0.0, max = 1.0)
        v = Float(value)
        return min if v < min
        return max if v > max

        v
      end

      def lerp(a, b, u)
        fa = Float(a)
        fb = Float(b)
        fa + (fb - fa) * Float(u)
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

        0.5 - 0.5 * Math.cos(Math::PI * u)
      end

      # Named easing curves accepted by `Ease.apply` and built-in transitions.
      CURVES = %i[
        linear smoothstep smootherstep in_cubic out_cubic in_out_cubic
        in_out_quint out_back in_back
      ].freeze

      # Evaluates a named curve from `CURVES` (defaults nil to `:linear`).
      def apply(name, u)
        sym = (name || :linear).to_sym
        raise ArgumentError, "Unknown ease curve: #{name.inspect}" unless CURVES.include?(sym)

        public_send(sym, u)
      end

      # --- Perceptual OKLab Color Interpolation ----------------------------
      # Uses Björn Ottosson's OKLab color space (sRGB -> linear -> LMS -> OKLab)
      # so cross-palette blends stay perceptually smooth without muddy sRGB midpoints.

      # Parses `#rgb` or `#rrggbb` into `[r, g, b]` integers (`0..255`).
      def hex_to_rgb(hex)
        clean = hex.to_s.strip.delete_prefix("#")
        clean = clean.chars.map { |ch| ch * 2 }.join if clean.length == 3
        raise ArgumentError, "Invalid hex color: #{hex.inspect}" unless clean.match?(/\A[0-9a-fA-F]{6}\z/)

        clean.scan(/../).map { |pair| Integer(pair, 16) }
      end

      def rgb_to_hex(r, g, b)
        format(
          "#%02x%02x%02x",
          Float(r).round.clamp(0, 255),
          Float(g).round.clamp(0, 255),
          Float(b).round.clamp(0, 255)
        )
      end

      def srgb_to_linear(channel)
        c = Float(channel) / 255.0
        c <= 0.04045 ? c / 12.92 : ((c + 0.055) / 1.055)**2.4
      end

      def linear_to_srgb(channel)
        c = clamp(channel)
        s = c <= 0.0031308 ? 12.92 * c : 1.055 * (c**(1.0 / 2.4)) - 0.055
        (s * 255.0).round.clamp(0, 255)
      end

      def rgb_to_oklab(rgb)
        r = srgb_to_linear(rgb[0])
        g = srgb_to_linear(rgb[1])
        b = srgb_to_linear(rgb[2])

        l = 0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b
        m = 0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b
        s = 0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b

        l_ = Math.cbrt(l)
        m_ = Math.cbrt(m)
        s_ = Math.cbrt(s)

        [
          0.2104542553 * l_ + 0.7936177850 * m_ - 0.0040720468 * s_,
          1.9779984951 * l_ - 2.4285922050 * m_ + 0.4505937099 * s_,
          0.0259040371 * l_ + 0.7827717662 * m_ - 0.8086757660 * s_
        ]
      end

      def oklab_to_rgb(lab)
        l_, a, b = lab
        l = (l_ + 0.3963377774 * a + 0.2158037573 * b)**3
        m = (l_ - 0.1055613458 * a - 0.0638541728 * b)**3
        s = (l_ - 0.0894841775 * a - 1.2914855480 * b)**3

        r = +4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s
        g = -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s
        bl = -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s

        [linear_to_srgb(r), linear_to_srgb(g), linear_to_srgb(bl)]
      end

      # Perceptually blends two hex colors (`#rgb` / `#rrggbb`) in OKLab for `u` in `[0, 1]`,
      # returning a lowercase `#rrggbb` string (exact inputs at `u <= 0` / `u >= 1`).
      def lerp_color(hex_a, hex_b, u)
        c = clamp(u)
        return hex_a if c <= 0.0
        return hex_b if c >= 1.0

        lab_a = rgb_to_oklab(hex_to_rgb(hex_a))
        lab_b = rgb_to_oklab(hex_to_rgb(hex_b))
        mixed = [
          lerp(lab_a[0], lab_b[0], c),
          lerp(lab_a[1], lab_b[1], c),
          lerp(lab_a[2], lab_b[2], c)
        ]
        rgb_to_hex(*oklab_to_rgb(mixed))
      end
    end
  end
end
