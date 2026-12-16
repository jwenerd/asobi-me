# frozen_string_literal: true

require "digest"

module Studio
  # Local deterministic seamless texture registry (`assets/textures/`).
  # Supports curated CC0 catalog symbols/aliases, auto-discovered files in `assets/textures/`,
  # and direct PNG/JPG/WebP file paths.
  module Textures
    TEXTURES_DIR = File.join(Studio::ASSETS_DIR, "textures")
    SUPPORTED_EXTS = %w[.jpg .jpeg .png .webp].freeze

    MIME_BY_EXT = {
      ".jpg"  => "image/jpeg",
      ".jpeg" => "image/jpeg",
      ".png"  => "image/png",
      ".webp" => "image/webp"
    }.freeze

    TextureSpec = Data.define(:key, :path, :mime, :default_blend, :grayscale)

    CATALOG_META = {
      cardboard_fluted:     { file: "cardboard-fluted.jpg",     default_blend: :normal,     grayscale: false }.freeze,
      ceramic_porcelain:    { file: "ceramic-porcelain.jpg",    default_blend: :multiply,   grayscale: false }.freeze,
      clay_plaster:         { file: "clay-plaster.jpg",         default_blend: :normal,     grayscale: false }.freeze,
      clay_raw_sculpt:      { file: "clay-raw-sculpt.jpg",      default_blend: :soft_light, grayscale: true }.freeze,
      concrete_smooth:      { file: "concrete-smooth.jpg",      default_blend: :multiply,   grayscale: false }.freeze,
      cork_fine:            { file: "cork-fine.jpg",            default_blend: :normal,     grayscale: false }.freeze,
      denim_twill:          { file: "denim-twill.jpg",          default_blend: :normal,     grayscale: false }.freeze,
      foil_crumpled:        { file: "foil-crumpled.jpg",        default_blend: :soft_light, grayscale: true }.freeze,
      frost_snow_ice:       { file: "frost-snow-ice.jpg",       default_blend: :soft_light, grayscale: true }.freeze,
      ice_crystal:          { file: "ice-crystal.jpg",          default_blend: :soft_light, grayscale: true }.freeze,
      knit_yarn:            { file: "knit-yarn.jpg",            default_blend: :multiply,   grayscale: true }.freeze,
      leather_pebbled:      { file: "leather-pebbled.jpg",      default_blend: :soft_light, grayscale: true }.freeze,
      linen_woven:          { file: "linen-woven.jpg",          default_blend: :soft_light, grayscale: true }.freeze,
      marble_veined:        { file: "marble-veined.jpg",        default_blend: :normal,     grayscale: false }.freeze,
      moss_botanical:       { file: "moss-botanical.jpg",       default_blend: :normal,     grayscale: false }.freeze,
      paper_drawing_coarse: { file: "paper-drawing-coarse.jpg", default_blend: :multiply,   grayscale: false }.freeze,
      paper_handmade_beige: { file: "paper-handmade-beige.jpg", default_blend: :normal,     grayscale: false }.freeze,
      paper_kraft_fibrous:  { file: "paper-kraft-fibrous.jpg",  default_blend: :normal,     grayscale: false }.freeze,
      plaster_matte:        { file: "plaster-matte.jpg",        default_blend: :multiply,   grayscale: false }.freeze,
      snow_powder:          { file: "snow-powder.jpg",          default_blend: :multiply,   grayscale: false }.freeze,
      sponge_porous:        { file: "sponge-porous.jpg",        default_blend: :multiply,   grayscale: true }.freeze,
      terracotta_raw:       { file: "terracotta-raw.jpg",       default_blend: :normal,     grayscale: false }.freeze,
      terrazzo_speckled:    { file: "terrazzo-speckled.jpg",    default_blend: :normal,     grayscale: false }.freeze,
      wicker_woven:         { file: "wicker-woven.jpg",         default_blend: :soft_light, grayscale: true }.freeze,
      wood_oak_grain:       { file: "wood-oak-grain.jpg",       default_blend: :normal,     grayscale: false }.freeze,
      wool_felt:            { file: "wool-felt.jpg",            default_blend: :soft_light, grayscale: true }.freeze
    }.freeze

    CATALOG = {}.tap do |catalog|
      CATALOG_META.each do |key, meta|
        path = File.join(TEXTURES_DIR, meta[:file])
        ext = File.extname(meta[:file]).downcase
        catalog[key] = TextureSpec.new(
          key:,
          path:,
          mime:          MIME_BY_EXT.fetch(ext),
          default_blend: meta[:default_blend],
          grayscale:     meta[:grayscale]
        )
      end
    end.freeze

    ALIASES = {
      cardboard:      :cardboard_fluted,
      clay:           :clay_plaster,
      clay_sculpt:    :clay_raw_sculpt,
      concrete:       :concrete_smooth,
      terracotta:     :terracotta_raw,
      porcelain:      :ceramic_porcelain,
      snow:           :snow_powder,
      foil:           :foil_crumpled,
      frost:          :frost_snow_ice,
      ice:            :ice_crystal,
      felt:           :wool_felt,
      linen:          :linen_woven,
      denim:          :denim_twill,
      knit:           :knit_yarn,
      moss:           :moss_botanical,
      plaster:        :plaster_matte,
      terrazzo:       :terrazzo_speckled,
      marble:         :marble_veined,
      cork:           :cork_fine,
      oak:            :wood_oak_grain,
      wood:           :wood_oak_grain,
      wicker:         :wicker_woven,
      leather:        :leather_pebbled,
      sponge:         :sponge_porous,
      paper_coarse:   :paper_drawing_coarse,
      paper_handmade: :paper_handmade_beige,
      paper_kraft:    :paper_kraft_fibrous
    }.freeze

    @data_uri_cache = {}
    @asset_id_cache = {}

    module_function

    def available(textures_dir: TEXTURES_DIR)
      return [] unless Dir.exist?(textures_dir)

      texture_files(textures_dir).map do |file|
        stem_sym = File.basename(file, File.extname(file)).downcase.tr("-", "_").to_sym
        CATALOG.fetch(stem_sym) { spec_from_path(file) }
      end.sort_by(&:key)
    end

    def resolve(source, textures_dir: TEXTURES_DIR)
      return source if source.is_a?(TextureSpec)

      if source.is_a?(Symbol) || source.is_a?(String)
        found = resolve_by_name_or_path(source.to_s.strip, textures_dir:)
        return found if found
      end

      known = available(textures_dir:).map(&:key).join(", ")
      raise ArgumentError, "Unknown texture #{source.inspect}. Available in assets/textures/: #{known}"
    end

    def resolve_by_name_or_path(raw, textures_dir:)
      sym = raw.downcase.tr(" -", "_").to_sym
      mapped = ALIASES.fetch(sym, sym)

      if CATALOG_META.key?(mapped)
        candidate = File.join(textures_dir, CATALOG_META[mapped][:file])
        if File.file?(candidate)
          return textures_dir == TEXTURES_DIR ? CATALOG.fetch(mapped) : spec_from_catalog(mapped, candidate)
        end
      end

      [raw, File.join(textures_dir, raw)].each do |candidate|
        return spec_from_path(candidate) if File.file?(candidate)
      end

      return nil unless Dir.exist?(textures_dir)

      norm_query = normalize_name(raw)
      match = texture_files(textures_dir).find do |file|
        normalize_name(File.basename(file, File.extname(file))) == norm_query
      end
      match ? spec_from_path(match) : nil
    end
    private_class_method :resolve_by_name_or_path

    def data_uri(spec)
      resolved = resolve(spec)
      cache_key = file_cache_key(resolved.path)
      @data_uri_cache[cache_key] ||= begin
        bytes = File.binread(resolved.path)
        encoded = [bytes].pack("m0")
        "data:#{resolved.mime};base64,#{encoded}"
      end
    end

    def asset_id(spec)
      resolved = resolve(spec)
      cache_key = file_cache_key(resolved.path)
      @asset_id_cache[cache_key] ||= begin
        digest = Digest::SHA256.file(resolved.path).hexdigest[0, 10]
        "mat-img-#{digest}"
      end
    end

    def file_cache_key(path)
      stat = File.stat(path)
      [path, Float(stat.mtime), stat.size]
    end
    private_class_method :file_cache_key

    def texture_files(textures_dir)
      Dir.glob(File.join(textures_dir, "*")).select do |file|
        File.file?(file) && SUPPORTED_EXTS.include?(File.extname(file).downcase)
      end.sort
    end
    private_class_method :texture_files

    def spec_from_catalog(key, path)
      meta = CATALOG_META.fetch(key)
      ext = File.extname(path).downcase
      TextureSpec.new(
        key:,
        path:          File.expand_path(path),
        mime:          MIME_BY_EXT.fetch(ext),
        default_blend: meta[:default_blend],
        grayscale:     meta[:grayscale]
      )
    end
    private_class_method :spec_from_catalog

    def spec_from_path(file_path)
      expanded = File.expand_path(file_path)
      ext = File.extname(expanded).downcase
      mime = MIME_BY_EXT.fetch(ext) do
        raise ArgumentError, "Unsupported texture extension #{ext.inspect} for #{file_path}"
      end

      stem = File.basename(expanded, ext)
      key = stem.downcase.gsub(/[^a-z0-9]+/, "_").gsub(/\A_+|_+\z/, "").to_sym
      meta = CATALOG_META[key]
      TextureSpec.new(
        key:,
        path:          expanded,
        mime:,
        default_blend: meta ? meta[:default_blend] : :normal,
        grayscale:     meta ? meta[:grayscale] : false
      )
    end
    private_class_method :spec_from_path

    def normalize_name(name)
      name.to_s.downcase.gsub(/[^a-z0-9]/, "")
    end
    private_class_method :normalize_name
  end
end
