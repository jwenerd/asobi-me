# frozen_string_literal: true

require "studio/effects/base"
require "studio/effects/paper"
require "studio/effects/crt"
require "studio/effects/canvas"
require "studio/effects/risograph"
require "studio/effects/lenticular"
require "studio/effects/cross_stitch"
require "studio/effects/watercolor"
require "studio/effects/svg_compositor"

module Studio
  # Opt-in tactile canvas effects system (`Studio::Effects`).
  module Effects
    PRESETS = {
      paper: -> { paper },
      aged_paper: -> { paper(stock: :parchment, discoloration: 0.55, crumple: 0.35, grain: 0.40) },
      crumpled_paper: -> { paper(stock: :cream, discoloration: 0.20, crumple: 0.70, grain: 0.35) },
      newsprint: -> { paper(stock: :newsprint, discoloration: 0.40, crumple: 0.25, grain: 0.50) },
      crt: -> { crt },
      crt_amber: lambda {
        crt(phosphor: :amber, scanlines: 0.65, bloom: 0.55, chromatic: 0.0, hum_bar: 0.30, flicker: 0.12)
      },
      crt_green: lambda {
        crt(phosphor: :green, scanlines: 0.60, bloom: 0.65, chromatic: 0.0, hum_bar: 0.30, flicker: 0.12)
      },
      crt_pvm: lambda {
        crt(phosphor: :rgb, scanlines: 0.65, bloom: 0.35, chromatic: 0.18, hum_bar: 0.08, flicker: 0.04, vignette: 0.35)
      },
      canvas: -> { canvas },
      linen_canvas: lambda {
        canvas(fabric: :linen, weave: 0.65, thread_scale: 1.15, tooth: 0.50, frame: :stretcher, aging: 0.22)
      },
      raw_canvas: lambda {
        canvas(fabric: :raw, weave: 0.72, thread_scale: 1.25, tooth: 0.60, frame: :stretcher, aging: 0.45)
      },
      easel_canvas: lambda {
        canvas(fabric: :linen, weave: 0.60, thread_scale: 1.0, tooth: 0.55, frame: :easel, aging: 0.25)
      },
      risograph: -> { risograph },
      riso_zine: lambda {
        risograph(misregistration: 0.65, grain: 0.75, ink_bleed: 0.40, stock: :newsprint, paper_aging: 0.30, boil: 3)
      },
      screenprint: lambda {
        risograph(misregistration: 0.35, grain: 0.65, ink_bleed: 0.15, stock: :bright, paper_aging: 0.05)
      },
      lenticular: -> { lenticular },
      prismatic_sheet: lambda {
        lenticular(
          pitch:       3.6,
          parallax:    0.50,
          dispersion:  0.72,
          rib_sheen:   0.42,
          tilt:        0.38,
          orientation: :vertical,
          substrate:   :none
        )
      },
      lenticular_card: lambda {
        lenticular(
          pitch:       7.5,
          parallax:    0.68,
          dispersion:  0.48,
          rib_sheen:   0.55,
          tilt:        0.30,
          orientation: :vertical,
          substrate:   :dark_foil
        )
      },
      holo_foil: lambda {
        lenticular(
          pitch:       4.2,
          parallax:    0.48,
          dispersion:  0.82,
          rib_sheen:   0.50,
          tilt:        0.65,
          orientation: :vertical,
          substrate:   :dark_foil
        )
      },
      cross_stitch: -> { cross_stitch },
      linen_aida: lambda {
        cross_stitch(fabric: :linen, pitch: 9.5, relief: 0.78, weave: 0.72, aging: 0.30)
      },
      fine_needlepoint: lambda {
        cross_stitch(fabric: :ecru, pitch: 5.0, relief: 0.52, weave: 0.45, aging: 0.10)
      },
      midnight_sampler: lambda {
        cross_stitch(fabric: :navy, pitch: 8.0, relief: 0.72, weave: 0.62, aging: 0.22)
      },
      watercolor: -> { watercolor },
      wet_on_wet: lambda {
        watercolor(stock: :rough, pooling: 0.72, bloom: 0.82, granulation: 0.62, tooth: 0.65, aging: 0.24)
      },
      hot_press_wash: lambda {
        watercolor(stock: :hot_press, pooling: 0.48, bloom: 0.22, granulation: 0.28, tooth: 0.22, aging: 0.10)
      },
      sumi_wash: lambda {
        watercolor(stock: :washi, pooling: 0.62, bloom: 0.58, granulation: 0.68, tooth: 0.58, aging: 0.28, boil: 4)
      }
    }.freeze

    module_function

    def preset_names
      PRESETS.keys
    end

    def paper(**)
      Paper.new(**)
    end

    def crt(**)
      Crt.new(**)
    end

    def canvas(**)
      Canvas.new(**)
    end

    def risograph(**)
      Risograph.new(**)
    end

    def lenticular(**)
      Lenticular.new(**)
    end

    def cross_stitch(**)
      CrossStitch.new(**)
    end

    def watercolor(**)
      Watercolor.new(**)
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
