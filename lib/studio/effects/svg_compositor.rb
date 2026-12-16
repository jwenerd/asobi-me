# frozen_string_literal: true

require "cgi"

module Studio
  module Effects
    # Deterministic SVG post-processor that injects `Studio::Effects::Base#render` layers
    # (defs, substrate, coupled artwork wrapper, and overlay) into either full `<svg>`
    # documents or inner SVG fragments.
    module SvgCompositor
      SVG_OPEN_RE = %r{\A(\s*<svg\b[^>]*>)(.*)(</svg>\s*)\z}m
      VIEWBOX_RE = /\bviewBox=["']\s*([-+]?\d*\.?\d+)\s+([-+]?\d*\.?\d+)\s+([-+]?\d*\.?\d+)\s+([-+]?\d*\.?\d+)\s*["']/
      LEADING_BG_RECT_RE = %r{\A<rect\s+x="[^"]+"\s+y="[^"]+"\s+width="[^"]+"\s+height="[^"]+"\s+fill="[^"]+"\s*/>}
      DEFS_RE = %r{<defs>(.*?)</defs>}m

      module_function

      # Wraps a full `<svg>...</svg>` document with the given `effect`.
      # Returns `svg_string` unchanged when `effect` is `nil`.
      def apply(svg_string, effect, width: nil, height: nil, view_box: nil, t: 0.0, frame: 0, layer_set: nil)
        return svg_string if effect.nil?

        match = SVG_OPEN_RE.match(svg_string)
        raise ArgumentError, "Invalid SVG document passed to SvgCompositor.apply" unless match

        open_tag = match[1]
        inner = match[2]
        close_tag = match[3]

        vb = resolve_view_box(open_tag, view_box:, width:, height:)
        layers = layer_set || effect.render(x: vb[0], y: vb[1], width: vb[2], height: vb[3], t:, frame:)

        inner = inner.sub(LEADING_BG_RECT_RE, "") unless layers.substrate_svg.empty?

        existing_defs = +""
        inner_without_defs = inner.gsub(DEFS_RE) do
          existing_defs << Regexp.last_match(1)
          ""
        end

        composed = compose_layers(inner_without_defs, layers, view_box: vb, existing_defs:)
        "#{open_tag}#{composed}#{close_tag}"
      end

      # Wraps an inner SVG fragment (no `<svg>` root tag) with the given `effect`.
      # Returns `fragment_string` unchanged when `effect` is `nil`.
      def apply_fragment(fragment_string, effect, view_box:, t: 0.0, frame: 0, layer_set: nil)
        return fragment_string if effect.nil?

        vb = view_box.map { |v| Float(v) }
        layers = layer_set || effect.render(x: vb[0], y: vb[1], width: vb[2], height: vb[3], t:, frame:)
        existing_defs = +""
        stripped = fragment_string.gsub(DEFS_RE) do
          existing_defs << Regexp.last_match(1)
          ""
        end
        compose_layers(stripped, layers, view_box: vb, existing_defs:)
      end

      def resolve_view_box(open_tag, view_box:, width:, height:)
        return view_box.map { |v| Float(v) } if view_box

        if (vb_match = VIEWBOX_RE.match(open_tag))
          return vb_match.captures.map { |v| Float(v) }
        end

        raise ArgumentError, "Cannot resolve viewBox from SVG tag and no width/height provided" unless width && height

        [0.0, 0.0, Float(width), Float(height)]
      end
      private_class_method :resolve_view_box

      def compose_layers(artwork_svg, layers, view_box:, existing_defs:)
        vx, vy, vw, vh = view_box
        coords = "#{fmt(vx)}_#{fmt(vy)}_#{fmt(vw)}_#{fmt(vh)}".tr(".-", "pm")
        clip_id = "asobi-fx-clip-#{coords}"
        clip_def = %(<clipPath id="#{clip_id}">) \
                   "<rect x=\"#{fmt(vx)}\" y=\"#{fmt(vy)}\" width=\"#{fmt(vw)}\" height=\"#{fmt(vh)}\"/>" \
                   "</clipPath>"

        defs_body = "#{existing_defs}#{clip_def}#{layers.defs_svg}"
        defs_tag = defs_body.empty? ? "" : "<defs>#{defs_body}</defs>"

        out = +""
        out << defs_tag
        out << %(<g clip-path="url(##{clip_id})">)
        out << %(<g data-asobi-fx="substrate">#{layers.substrate_svg}</g>) unless layers.substrate_svg.empty?

        wrapped_artwork = layers.artwork_wrap ? layers.artwork_wrap.call(artwork_svg) : artwork_svg
        out << %(<g data-asobi-fx="artwork"#{format_attrs(layers.artwork_attrs)}>#{wrapped_artwork}</g>)
        unless layers.overlay_svg.empty?
          out << %(<g data-asobi-fx="overlay" pointer-events="none">#{layers.overlay_svg}</g>)
        end
        out << "</g>"
        out
      end
      private_class_method :compose_layers

      def format_attrs(attrs)
        return "" if attrs.nil? || attrs.empty?

        attrs.map do |key, value|
          %( #{key}="#{CGI.escapeHTML(value.to_s)}")
        end.join
      end
      private_class_method :format_attrs

      def fmt(num)
        str = format("%.4f", Float(num)).sub(/\.?0+\z/, "")
        str == "-0" ? "0" : str
      end
      private_class_method :fmt
    end
  end
end
