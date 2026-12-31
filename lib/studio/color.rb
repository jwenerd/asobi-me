# frozen_string_literal: true

module Studio
  # Hex/RGB parsing, perceptual OKLab blending, multi-stop palette sampling, and tint/shade ramps.
  module Color
    SPACES = %i[oklab rgb].freeze

    module_function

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

    # Converts HSV (`hue_deg` wrapped to `0..360`, `sat` in `0..1`, `val` in `0..1`) to `#rrggbb`.
    def hsv_to_hex(hue_deg, sat, val)
      h = (Float(hue_deg) % 360.0) / 60.0
      s = Float(sat).clamp(0.0, 1.0)
      v = Float(val).clamp(0.0, 1.0)
      c = v * s
      x = c * (1.0 - ((h % 2.0) - 1.0).abs)
      m = v - c

      r1, g1, b1 = case h.floor
                   when 0 then [c, x, 0.0]
                   when 1 then [x, c, 0.0]
                   when 2 then [0.0, c, x]
                   when 3 then [0.0, x, c]
                   when 4 then [x, 0.0, c]
                   else        [c, 0.0, x]
                   end

      rgb_to_hex((r1 + m) * 255.0, (g1 + m) * 255.0, (b1 + m) * 255.0)
    end

    def srgb_to_linear(channel)
      c = Float(channel) / 255.0
      c <= 0.04045 ? c / 12.92 : ((c + 0.055) / 1.055)**2.4
    end

    def linear_to_srgb(channel)
      c = Float(channel).clamp(0.0, 1.0)
      s = c <= 0.0031308 ? 12.92 * c : 1.055 * (c**(1.0 / 2.4)) - 0.055
      (s * 255.0).round.clamp(0, 255)
    end

    # Converts `[r, g, b]` (`0..255`) into Björn Ottosson's perceptual OKLab `[L, a, b]`.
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

    # Interpolates between two hex colors (`#rgb` or `#rrggbb`) at `u` in `[0, 1]`.
    # Uses perceptual OKLab by default (`space: :oklab`), or channel-wise `:rgb`.
    def lerp(hex_a, hex_b, u, space: :oklab)
      space_sym = space.to_sym
      raise ArgumentError, "Unknown color space: #{space.inspect}" unless SPACES.include?(space_sym)

      c = Float(u).clamp(0.0, 1.0)
      return hex_a if c <= 0.0
      return hex_b if c >= 1.0

      rgb_a = hex_to_rgb(hex_a)
      rgb_b = hex_to_rgb(hex_b)

      if space_sym == :rgb
        return rgb_to_hex(
          rgb_a[0] + (rgb_b[0] - rgb_a[0]) * c,
          rgb_a[1] + (rgb_b[1] - rgb_a[1]) * c,
          rgb_a[2] + (rgb_b[2] - rgb_a[2]) * c
        )
      end

      lab_a = rgb_to_oklab(rgb_a)
      lab_b = rgb_to_oklab(rgb_b)
      mixed = [
        lab_a[0] + (lab_b[0] - lab_a[0]) * c,
        lab_a[1] + (lab_b[1] - lab_a[1]) * c,
        lab_a[2] + (lab_b[2] - lab_a[2]) * c
      ]
      rgb_to_hex(*oklab_to_rgb(mixed))
    end

    # Samples a multi-stop array of hex colors smoothly at `t` in `[0, 1]`.
    def sample(colors, t, space: :oklab)
      raise ArgumentError, "Color list cannot be empty" if colors.empty?

      c = Float(t).clamp(0.0, 1.0)
      return colors.first if colors.size == 1 || c <= 0.0
      return colors.last if c >= 1.0

      scaled = c * (colors.length - 1)
      idx = scaled.floor
      frac = scaled - idx
      next_idx = [idx + 1, colors.length - 1].min
      lerp(colors[idx], colors[next_idx], frac, space:)
    end

    # Blends two palette Hashes (by matching key) or Arrays (element-wise) in `space`.
    def lerp_palette(palette_a, palette_b, u, space: :oklab)
      space_sym = space.to_sym
      raise ArgumentError, "Unknown color space: #{space.inspect}" unless SPACES.include?(space_sym)

      c = Float(u).clamp(0.0, 1.0)
      if palette_a.is_a?(Hash)
        raise ArgumentError, "palette_b must be a Hash" unless palette_b.is_a?(Hash)
        return palette_a if c <= 0.0
        return palette_b if c >= 1.0

        return palette_a.each_with_object({}) do |(key, hex_a), out|
          out[key] = lerp(hex_a, palette_b.fetch(key), c, space: space_sym)
        end
      end

      arr_a = Array(palette_a)
      arr_b = Array(palette_b)
      raise ArgumentError, "Color palette cannot be empty" if arr_a.empty? || arr_b.empty?
      return arr_a if c <= 0.0
      return arr_b if c >= 1.0

      arr_a.each_with_index.map do |hex_a, idx|
        lerp(hex_a, arr_b[idx % arr_b.size], c, space: space_sym)
      end
    end

    def tint(hex, amount, space: :oklab)
      lerp(hex, "#ffffff", amount, space:)
    end

    def shade(hex, amount, target: "#000000", space: :oklab)
      lerp(hex, target, amount, space:)
    end

    # Builds a 5-step shading ramp (`base`, `shade`, `deep`, `rim`, `highlight`) for 2.5D forms.
    def ramp(hex, shade_target: "#090814", space: :oklab)
      {
        base:      hex.to_s,
        shade:     shade(hex, 0.26, target: shade_target, space:),
        deep:      shade(hex, 0.44, target: shade_target, space:),
        rim:       tint(hex, 0.28, space:),
        highlight: tint(hex, 0.65, space:)
      }.freeze
    end
  end
end
