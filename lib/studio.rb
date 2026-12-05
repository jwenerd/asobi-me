# frozen_string_literal: true

$LOAD_PATH.unshift(__dir__) unless $LOAD_PATH.include?(__dir__)

require "asobi"

module Studio
  ROOT = File.expand_path("..", __dir__)
  SKETCHES_DIR = File.join(ROOT, "sketches")
  SEQUENCES_DIR = File.join(ROOT, "sequences")
  EXPORTS_DIR = File.join(ROOT, "exports")
  ASSETS_DIR = File.join(ROOT, "assets")
  TEMPLATES_DIR = File.join(ROOT, "templates")
  SITE_DIR = File.join(ROOT, "_site")
end

require "studio/palettes"
require "studio/stage"
require "studio/sketch"
require "studio/exporter"
require "studio/site_builder"
require "studio/sequence"
