# frozen_string_literal: true

require "studio/effects/base"
require "studio/effects/paper"
require "studio/effects/svg_compositor"

module Studio
  # Opt-in tactile canvas effects system (`Studio::Effects`).
  module Effects
    PRESETS = {
      paper:          -> { paper },
      aged_paper:     -> { paper(stock: :parchment, discoloration: 0.55, crumple: 0.35, grain: 0.40) },
      crumpled_paper: -> { paper(stock: :cream, discoloration: 0.20, crumple: 0.70, grain: 0.35) },
      newsprint:      -> { paper(stock: :newsprint, discoloration: 0.40, crumple: 0.25, grain: 0.50) }
    }.freeze

    module_function

    def preset_names
      PRESETS.keys
    end

    def paper(**)
      Paper.new(**)
    end

    def resolve(spec)
      case spec
      when nil
        nil
      when Base
        spec
      when Symbol, String
        key = spec.to_sym
        factory = PRESETS.fetch(key) do
          raise ArgumentError, "Unknown canvas effect preset: #{spec.inspect} (known: #{PRESETS.keys.join(', ')})"
        end
        factory.call
      else
        raise ArgumentError, "Expected nil, preset Symbol, or Studio::Effects::Base, got #{spec.inspect}"
      end
    end
  end
end
