# frozen_string_literal: true

$LOAD_PATH.unshift(__dir__) unless $LOAD_PATH.include?(__dir__)

require "asobi"

module Studio
  ROOT = File.expand_path("..", __dir__)
  SKETCHES_DIR = File.join(ROOT, "sketches")
  SEQUENCES_DIR = File.join(ROOT, "sequences")
  SERIES_DIR = File.join(ROOT, "series")
  EXPORTS_DIR = File.join(ROOT, "exports")
  ASSETS_DIR = File.join(ROOT, "assets")
  TEMPLATES_DIR = File.join(ROOT, "templates")
  SITE_DIR = File.join(ROOT, "_site")

  module_function

  # Empty-safe composition of `Asobi::Art` or `Asobi::Motion` values.
  def compose(*items)
    list = items.flatten(1).compact
    return Asobi.nothing if list.empty?
    return list.first if list.size == 1

    if list.any?(Asobi::Motion)
      acc = list.first
      list.drop(1).each { |item| acc += item }
      return acc
    end

    Asobi::Many.new(list)
  end
end

require "studio/palettes"
require "studio/fonts"
require "studio/textures"
require "studio/typography"
require "studio/color"
require "studio/ease"
require "studio/geometry"
require "studio/layout"
require "studio/pixel_grid"
require "studio/voxel"
require "studio/effects"
require "studio/materials"
require "studio/stage"
require "studio/sketch"
require "studio/exporter"
require "studio/loop_renderer"
require "studio/site_builder"
require "studio/sequence"
