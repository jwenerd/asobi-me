# frozen_string_literal: true

require "fileutils"
require "net/http"
require "tmpdir"
require "uri"

module Studio
  # Local deterministic font registry (`assets/fonts/`) and Google Fonts TrueType fetcher.
  # Supports semantic roles (`:cute`, `:fredoka`), direct `.ttf`/`.otf`/`.woff` paths,
  # or auto-discovered `assets/fonts/*` files downloaded via `bin/fetch-font`.
  module Fonts
    FONTS_DIR = File.join(Studio::ASSETS_DIR, "fonts")
    SUPPORTED_EXTS = %w[.ttf .otf .woff].freeze

    FORMAT_BY_EXT = {
      ".ttf"  => { format: "truetype", mime: "font/ttf" }.freeze,
      ".otf"  => { format: "opentype", mime: "font/otf" }.freeze,
      ".woff" => { format: "woff", mime: "font/woff" }.freeze
    }.freeze

    WEIGHT_NAMES = {
      100 => "Thin",
      200 => "ExtraLight",
      300 => "Light",
      400 => "Regular",
      500 => "Medium",
      600 => "SemiBold",
      700 => "Bold",
      800 => "ExtraBold",
      900 => "Black"
    }.freeze

    FontSpec = Data.define(:key, :family, :path, :weight, :style, :format, :mime)

    CATALOG = {
      cute: FontSpec.new(
        key:    :cute,
        family: "Fredoka",
        path:   File.join(FONTS_DIR, "Fredoka-SemiBold.ttf"),
        weight: 600,
        style:  "normal",
        format: "truetype",
        mime:   "font/ttf"
      )
    }.freeze

    ALIASES = {
      fredoka: :cute
    }.freeze

    module_function

    def available(fonts_dir: FONTS_DIR)
      return [] unless Dir.exist?(fonts_dir)

      font_files(fonts_dir).map { |file| spec_from_path(file) }
    end

    def resolve(font, fonts_dir: FONTS_DIR)
      return font if font.is_a?(FontSpec)

      if font.is_a?(Symbol) || font.is_a?(String)
        raw = font.to_s.strip
        sym = raw.downcase.tr(" -", "_").to_sym
        mapped = ALIASES.fetch(sym, sym)

        if CATALOG.key?(mapped)
          spec = CATALOG.fetch(mapped)
          unless File.file?(spec.path)
            raise ArgumentError, "Font file missing for #{font.inspect}: #{spec.path}. " \
                                 "Run `bin/fetch-font \"#{spec.family}\" --weight #{spec.weight}`."
          end
          return spec
        end

        direct_candidates = [raw, File.join(fonts_dir, raw)]
        direct_candidates.each do |candidate|
          return spec_from_path(candidate) if File.file?(candidate)
        end

        normalized_query = normalize_name(raw)
        if Dir.exist?(fonts_dir)
          files = font_files(fonts_dir)
          exact_stem = files.find { |f| normalize_name(File.basename(f, File.extname(f))) == normalized_query }
          return spec_from_path(exact_stem) if exact_stem

          family_match = files.find do |f|
            stem = File.basename(f, File.extname(f)).split("-", 2).first
            normalize_name(stem) == normalized_query
          end
          return spec_from_path(family_match) if family_match
        end
      end

      raise ArgumentError, "Unknown font #{font.inspect}. Available in assets/fonts/: " \
                           "#{available(fonts_dir:).map { |s| File.basename(s.path) }.join(', ')}. " \
                           "Fetch from Google Fonts with: bin/fetch-font \"<Family>\" --weight <W>"
    end

    # Generates Base64-embedded `@font-face` CSS rules for SVG `<defs><style>` usage.
    def font_face_css(*fonts, fonts_dir: FONTS_DIR)
      specs = fonts.flatten.uniq.map { |f| resolve(f, fonts_dir:) }
      specs.map do |spec|
        encoded = [File.binread(spec.path)].pack("m0")
        <<~CSS.strip
          @font-face {
            font-family: '#{spec.family}';
            font-style: #{spec.style};
            font-weight: #{spec.weight};
            src: url('data:#{spec.mime};base64,#{encoded}') format('#{spec.format}');
          }
        CSS
      end.join("\n")
    end

    # Downloads a static TrueType `.ttf` font from Google Fonts into `out_dir`.
    def fetch_google_font(family, weight: 400, italic: false, out_dir: FONTS_DIR, force: false)
      clean_family = family.to_s.strip
      raise ArgumentError, "Font family name cannot be empty" if clean_family.empty?

      weight_int = Integer(weight)
      unless (100..900).cover?(weight_int)
        raise ArgumentError, "Font weight must be between 100 and 900 (got #{weight_int})"
      end

      filename = target_filename(clean_family, weight: weight_int, italic:)
      dest_path = File.join(out_dir, filename)
      return dest_path if !force && File.file?(dest_path)

      ttf_url = resolve_google_ttf_url(clean_family, weight: weight_int, italic:)
      ttf_bytes = http_get(ttf_url)

      FileUtils.mkdir_p(out_dir)
      Dir.mktmpdir("asobi-font-") do |tmp_dir|
        tmp_path = File.join(tmp_dir, filename)
        File.binwrite(tmp_path, ttf_bytes)
        Studio::Typography.inspect_font(tmp_path)
        FileUtils.cp(tmp_path, dest_path)
      end

      dest_path
    end

    def target_filename(family, weight: 400, italic: false)
      pascal_family = family.to_s.strip.split(/[^A-Za-z0-9]+/).reject(&:empty?).map do |part|
        part[0].upcase + part[1..]
      end.join
      weight_label = WEIGHT_NAMES.fetch(Integer(weight), Integer(weight).to_s)
      suffix = if italic
                 weight_label == "Regular" ? "Italic" : "#{weight_label}Italic"
               else
                 weight_label
               end
      "#{pascal_family}-#{suffix}.ttf"
    end

    def extract_google_ttf_url(css)
      text = css.to_s
      latin_match = text.match(%r{/\*\s*latin\s*\*/[^{]*\{[^}]*?url\((https://[^)\s]+?\.ttf)\)}im)
      return latin_match[1] if latin_match

      match = text.match(%r{url\((https://[^)\s]+?\.ttf)\)}i)
      return match[1] if match

      raise ArgumentError, "Could not find a static .ttf URL in Google Fonts CSS response"
    end

    def resolve_google_ttf_url(family, weight:, italic:)
      encoded_family = URI.encode_www_form_component(family).gsub("+", "%20")
      italic_flag = italic ? 1 : 0
      queries = ["https://fonts.googleapis.com/css2?family=#{encoded_family}:ital,wght@#{italic_flag},#{weight}"]
      queries << "https://fonts.googleapis.com/css2?family=#{encoded_family}:wght@#{weight}" unless italic
      queries << "https://fonts.googleapis.com/css2?family=#{encoded_family}" if weight == 400 && !italic

      last_error = nil
      queries.each do |css_url|
        css = http_get(css_url, headers: { "User-Agent" => "curl/8.0" })
        return extract_google_ttf_url(css)
      rescue StandardError => e
        last_error = e
      end

      raise ArgumentError, "Failed to resolve Google Font '#{family}' (weight #{weight}): #{last_error&.message}"
    end

    def http_get(url, headers: {}, limit: 5)
      raise ArgumentError, "Too many HTTP redirects while fetching #{url}" if limit <= 0

      uri = URI.parse(url)
      response = Net::HTTP.start(
        uri.host,
        uri.port,
        use_ssl:      uri.scheme == "https",
        open_timeout: 10,
        read_timeout: 20
      ) do |http|
        req = Net::HTTP::Get.new(uri)
        headers.each { |k, v| req[k] = v }
        http.request(req)
      end

      case response
      when Net::HTTPSuccess
        response.body
      when Net::HTTPRedirection
        location = response["location"]
        raise "Redirect without Location from #{url}" unless location

        http_get(URI.join(url, location).to_s, headers:, limit: limit - 1)
      else
        raise "HTTP #{response.code} #{response.message} for #{url}"
      end
    end

    def font_files(fonts_dir)
      Dir.glob(File.join(fonts_dir, "*")).select do |file|
        File.file?(file) && SUPPORTED_EXTS.include?(File.extname(file).downcase)
      end.sort
    end

    def spec_from_path(file_path)
      expanded = File.expand_path(file_path)
      ext = File.extname(expanded).downcase
      fmt_info = FORMAT_BY_EXT.fetch(ext) do
        raise ArgumentError, "Unsupported font extension #{ext.inspect} for #{file_path}"
      end

      stem = File.basename(expanded, ext)
      family_part, variant_part = stem.split("-", 2)
      family = family_part.gsub(/([a-z])([A-Z])/, '\1 \2')
      variant = variant_part.to_s
      style = variant.downcase.include?("italic") ? "italic" : "normal"
      clean_weight_name = variant.sub(/Italic\z/i, "")
      weight = WEIGHT_NAMES.invert.fetch(clean_weight_name, 400)

      FontSpec.new(
        key:    normalize_name(stem).to_sym,
        family:,
        path:   expanded,
        weight:,
        style:,
        format: fmt_info[:format],
        mime:   fmt_info[:mime]
      )
    end

    def normalize_name(name)
      name.to_s.downcase.gsub(/[^a-z0-9]/, "")
    end
  end
end
