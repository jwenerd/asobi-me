# frozen_string_literal: true

require_relative "lib/studio"

def resolve_sketch(slug_or_path)
  return slug_or_path if File.file?(slug_or_path)

  candidate = File.join(Studio::SKETCHES_DIR, slug_or_path, "sketch.rb")
  return candidate if File.file?(candidate)

  abort "Could not find sketch '#{slug_or_path}'. Run `rake list` to see available sketches."
end

desc "List all sketches in sketches/"
task :list do
  sketches = Dir.glob(File.join(Studio::SKETCHES_DIR, "*", "sketch.rb"))
  if sketches.empty?
    puts "No sketches yet. Create one with: bin/new-sketch my-piece"
  else
    sketches.each do |path|
      slug = File.basename(File.dirname(path))
      spec = File.join(File.dirname(path), "SPEC.md")
      status = File.file?(spec) ? "SPEC.md" : "no spec"
      puts format("  %-30s (%s)  %s", slug, status, path.sub("#{Studio::ROOT}/", ""))
    end
  end
end

desc "Scaffold a new sketch: rake 'new[slug,type,preset]' (type: generative|object|interactive)"
task :new, [:slug, :type, :preset] do |_t, args|
  abort "Usage: bundle exec rake 'new[my-sketch,generative,reel]'" if args[:slug].to_s.empty?

  cmd = [File.join(Studio::ROOT, "bin", "new-sketch"), args[:slug]]
  cmd += ["--type", args[:type]] unless args[:type].to_s.empty?
  cmd += ["--preset", args[:preset]] unless args[:preset].to_s.empty?
  sh(*cmd)
end

desc "Run live browser preview: rake 'live[slug]'"
task :live, [:slug] do |_t, args|
  abort "Usage: bundle exec rake 'live[01-generative-bloom]'" if args[:slug].to_s.empty?

  sh(File.join(Studio::ROOT, "bin", "live"), args[:slug])
end

desc "Export one sketch or all sketches to exports/: rake export or rake 'export[slug]'"
task :export, [:slug] do |_t, args|
  cmd = [File.join(Studio::ROOT, "bin", "export")]
  cmd << args[:slug] unless args[:slug].to_s.empty?
  sh(*cmd)
end

desc "Build static gallery site into _site/ (uses cached exports)"
task :site do
  sh(File.join(Studio::ROOT, "bin", "build-site"), "--prune")
end

namespace :site do
  desc "Remove generated _site/ directory"
  task :clean do
    FileUtils.rm_rf(Studio::SITE_DIR)
    puts "Removed _site/"
  end
end

namespace :media do
  desc "Convert a recording to MP4 via ffmpeg: rake 'media:mp4[path/to/clip.webm]'"
  task :mp4, [:input] do |_t, args|
    abort "Usage: bundle exec rake 'media:mp4[recording.webm]'" if args[:input].to_s.empty?

    sh(File.join(Studio::ROOT, "bin", "convert-video"), args[:input], "--mp4")
  end

  desc "Convert a recording to palette-optimized GIF via ffmpeg: rake 'media:gif[path/to/clip.webm]'"
  task :gif, [:input] do |_t, args|
    abort "Usage: bundle exec rake 'media:gif[recording.webm]'" if args[:input].to_s.empty?

    sh(File.join(Studio::ROOT, "bin", "convert-video"), args[:input], "--gif")
  end
end

desc "Check Ruby formatting and lint rules with RuboCop"
task :lint do
  sh(File.join(Studio::ROOT, "bin", "rubocop"))
end

namespace :lint do
  desc "Check JavaScript formatting and lint rules with Biome (infra/ + lib/studio/)"
  task :js do
    sh("npm", "run", "lint:js")
  end

  desc "Check JS types with TypeScript checkJs (tsc --noEmit)"
  task :types do
    sh("npm", "run", "typecheck:js")
  end

  desc "Run all Ruby and JavaScript lint/type checks"
  task all: ["lint", "lint:js", "lint:types"]
end

desc "Auto-format Ruby files with RuboCop (safe autocorrect)"
task :format do
  sh(File.join(Studio::ROOT, "bin", "rubocop"), "-a")
end

namespace :format do
  desc "Auto-format and fix JavaScript files with Biome (infra/ + lib/studio/)"
  task :js do
    sh("npm", "run", "format:js")
  end

  desc "Auto-format both Ruby and JavaScript files"
  task all: ["format", "format:js"]
end

desc "List all sequences in sequences/"
task :sequences do
  seqs = Dir.glob(File.join(Studio::SEQUENCES_DIR, "*", "sequence.rb"))
  if seqs.empty?
    puts "No sequences yet. Create one with: bin/new-sequence my-sequence"
  else
    seqs.each do |path|
      slug = File.basename(File.dirname(path))
      spec = File.join(File.dirname(path), "SPEC.md")
      status = File.file?(spec) ? "SPEC.md" : "no spec"
      puts format("  %-30s (%s)  %s", slug, status, path.sub("#{Studio::ROOT}/", ""))
    end
  end
end

namespace :sequence do
  desc "Scaffold a new sequence: rake 'sequence:new[slug,preset]'"
  task :new, [:slug, :preset] do |_t, args|
    abort "Usage: bundle exec rake 'sequence:new[my-seq,reel]'" if args[:slug].to_s.empty?

    cmd = [File.join(Studio::ROOT, "bin", "new-sequence"), args[:slug]]
    cmd += ["--preset", args[:preset]] unless args[:preset].to_s.empty?
    sh(*cmd)
  end

  desc "Build and open HTML timeline preview: rake 'sequence:preview[slug]'"
  task :preview, [:slug] do |_t, args|
    abort "Usage: bundle exec rake 'sequence:preview[01-solar-greenhouse]'" if args[:slug].to_s.empty?

    sh(File.join(Studio::ROOT, "bin", "preview-sequence"), args[:slug])
  end

  desc "Render sequence MP4 video: rake 'sequence:render[slug]'"
  task :render, [:slug] do |_t, args|
    abort "Usage: bundle exec rake 'sequence:render[01-solar-greenhouse]'" if args[:slug].to_s.empty?

    sh(File.join(Studio::ROOT, "bin", "render-sequence"), args[:slug])
  end
end

desc "Run studio unit and integration tests"
task :test do
  Dir.glob(File.join(Studio::ROOT, "test", "*_test.rb")).each do |test_file|
    ruby test_file
  end
end

namespace :test do
  desc "Run cloud agent Node.js unit tests (infra/shared + infra/webhook + infra/worker)"
  task :infra do
    sh("node", "--test", *Dir.glob(File.join(Studio::ROOT, "infra", "shared", "test", "*.test.mjs")))
    sh("node", "--test", *Dir.glob(File.join(Studio::ROOT, "infra", "webhook", "test", "*.test.mjs")))
    sh("node", "--test", *Dir.glob(File.join(Studio::ROOT, "infra", "worker", "test", "*.test.mjs")))
  end
end

def run_effect_sweep(slug:, variants:)
  require "fileutils"
  require "json"

  sketch_path = File.join(Studio::SKETCHES_DIR, slug, "sketch.rb")
  sweep_dir = File.join(Studio::EXPORTS_DIR, slug, "sweep")
  FileUtils.mkdir_p(sweep_dir)

  previous_live = ENV.fetch("ASOBI_LIVE", nil)
  ENV["ASOBI_LIVE"] = "0"
  Studio::Sketch.reset_stage!
  reel = Asobi::Sketch.evaluate(sketch_path)
  raise "Sketch error in #{sketch_path}: #{reel['error']}" if reel.is_a?(Hash) && reel["error"]

  shown = Asobi::Sketch.shown
  raise "Sketch #{sketch_path} did not call `show`" unless shown

  stage = Studio::Sketch.last_stage
  svg_opts = { on: shown.on, paper: shown.paper, grain: shown.grain }.compact
  every = shown.thing.respond_to?(:every) ? Float(shown.thing.every) : 0.0
  fps = Integer(reel.is_a?(Hash) ? (reel["fps"] || stage.fps) : stage.fps)

  rasterize_jobs = variants.map do |name, spec|
    t_val = Float(spec.fetch(:t, 0.0))
    frame_val = spec.fetch(:frame, (t_val * every * fps).round)
    art = if shown.thing.respond_to?(:at)
            shown.thing.at(t_val * every)
          else
            shown.thing
          end
    base_svg = Asobi::SVG.document(art, **svg_opts)
    effect = spec.fetch(:effect).call(stage)

    composited = Studio::Effects::SvgCompositor.apply(base_svg, effect, t: t_val, frame: frame_val)
    svg_path = File.join(sweep_dir, "#{name}.svg")
    File.write(svg_path, composited, encoding: "UTF-8")

    # Upscale root width/height attributes to 1080x1080 for crisp PNG inspection
    hires_svg = composited.sub(/\bwidth="360"\s+height="360"/, 'width="1080" height="1080"')
    hires_svg_path = File.join(sweep_dir, "#{name}.hires.svg")
    File.write(hires_svg_path, hires_svg, encoding: "UTF-8")

    png_path = File.join(sweep_dir, "#{name}.png")
    { svg_path:, hires_svg_path:, png_path: }
  end

  node_script = <<~JS
    import { rasterizeSvgToPng } from "./infra/worker/src/rasterize_png.mjs";
    const jobs = JSON.parse(process.argv[1]);
    for (const job of jobs) {
      const res = await rasterizeSvgToPng({ svgPath: job.hires_svg_path, outPngPath: job.png_path, maxDim: 1080 });
      console.log(`Rendered ${res.outPngPath} (${res.width}x${res.height})`);
    }
  JS
  sh("node", "--input-type=module", "-e", node_script, JSON.generate(rasterize_jobs))
  rasterize_jobs.each { |job| FileUtils.rm_f(job[:hires_svg_path]) }
ensure
  ENV["ASOBI_LIVE"] = previous_live
end

namespace :effects do
  desc "Render 4-variant Paper parameter sweep SVGs and 1080x1080 PNGs for 39-paper-canvas-study"
  task :verify_paper do
    variants = {
      "01-fresh"      => { effect: lambda { |s|
        Studio::Effects.paper(stock: :cream, seed: s.seed, discoloration: 0.0, crumple: 0.0, grain: 0.35)
      } },
      "02-discolored" => { effect: lambda { |s|
        Studio::Effects.paper(stock: :cream, seed: s.seed, discoloration: 0.85, crumple: 0.0, grain: 0.40)
      } },
      "03-crumpled"   => { effect: lambda { |s|
        Studio::Effects.paper(stock: :cream, seed: s.seed, discoloration: 0.10, crumple: 0.85, grain: 0.35)
      } },
      "04-combined"   => { effect: ->(s) { Studio::Effects.paper(stock: :cream, seed: s.seed, discoloration: 0.65, crumple: 0.65, grain: 0.45) } }
    }
    run_effect_sweep(slug: "39-paper-canvas-study", variants:)
  end

  desc "Render 4-variant CRT parameter sweep SVGs and 1080x1080 PNGs for 40-crt-phosphor-study"
  task :verify_crt do
    variants = {
      "01-clean-rgb"          => {
        t:      0.0,
        frame:  0,
        effect: ->(s) { Studio::Effects.crt(seed: s.seed, scanlines: 0.35, bloom: 0.25, chromatic: 0.2, hum_bar: 0.0) }
      },
      "02-heavy-bloom-fringe" => {
        t:      0.35,
        frame:  63,
        effect: ->(s) { Studio::Effects.crt(seed: s.seed, scanlines: 0.65, bloom: 0.85, chromatic: 0.9, hum_bar: 0.4) }
      },
      "03-amber-terminal"     => {
        t:      0.65,
        frame:  117,
        effect: ->(s) { Studio::Effects.crt(seed: s.seed, phosphor: :amber, scanlines: 0.7, bloom: 0.6, hum_bar: 0.35) }
      },
      "04-green-scope"        => {
        t:      0.15,
        frame:  27,
        effect: ->(s) { Studio::Effects.crt(seed: s.seed, phosphor: :green, scanlines: 0.6, bloom: 0.7, hum_bar: 0.35) }
      }
    }
    run_effect_sweep(slug: "40-crt-phosphor-study", variants:)
  end

  desc "Render 4-variant Canvas parameter sweep SVGs and 1080x1080 PNGs for 41-woven-canvas-study"
  task :verify_canvas do
    variants = {
      "01-fine-gesso" => {
        effect: ->(s) { Studio::Effects.canvas(seed: s.seed, fabric: :gesso, weave: 0.35, thread_scale: 0.65, tooth: 0.3, frame: :none) }
      },
      "02-heavy-linen" => {
        effect: ->(s) { Studio::Effects.canvas(seed: s.seed, fabric: :linen, weave: 0.85, thread_scale: 1.4, tooth: 0.75, frame: :stretcher) }
      },
      "03-raw-aged" => {
        effect: ->(s) { Studio::Effects.canvas(seed: s.seed, fabric: :raw, weave: 0.7, tooth: 0.6, aging: 0.75, frame: :stretcher) }
      },
      "04-easel-framed" => {
        effect: ->(s) { Studio::Effects.canvas(seed: s.seed, fabric: :linen, weave: 0.6, tooth: 0.55, frame: :easel, aging: 0.25) }
      }
    }
    run_effect_sweep(slug: "41-woven-canvas-study", variants:)
  end

  desc "Render 4-variant Risograph parameter sweep SVGs and 1080x1080 PNGs for 42-risograph-print-study"
  task :verify_risograph do
    variants = {
      "01-tight-registration" => {
        effect: ->(s) { Studio::Effects.risograph(seed: s.seed, misregistration: 0.1, grain: 0.35, ink_bleed: 0.1) }
      },
      "02-heavy-misreg"       => {
        effect: ->(s) { Studio::Effects.risograph(seed: s.seed, misregistration: 0.9, grain: 0.45, ink_bleed: 0.25) }
      },
      "03-gritty-zine"        => {
        effect: ->(s) { Studio::Effects.risograph(seed: s.seed, misregistration: 0.6, grain: 0.9, ink_bleed: 0.5, stock: :newsprint, paper_aging: 0.35) }
      },
      "04-screenprint-bold"   => {
        effect: ->(s) { Studio::Effects.risograph(seed: s.seed, misregistration: 0.4, grain: 0.7, ink_bleed: 0.15, stock: :bright) }
      }
    }
    run_effect_sweep(slug: "42-risograph-print-study", variants:)
  end

  desc "Render 4-variant Lenticular parameter sweep SVGs and 1080x1080 PNGs for 55-lenticular-prism-study"
  task :verify_lenticular do
    variants = {
      "01-lenticular"      => {
        t:      0.0,
        frame:  0,
        effect: ->(s) { Studio::Effects.lenticular(seed: s.seed) }
      },
      "02-prismatic-sheet" => {
        t:      0.25,
        frame:  45,
        effect: ->(s) { Studio::Effects.lenticular(pitch: 3.6, parallax: 0.50, dispersion: 0.72, rib_sheen: 0.42, tilt: 0.38, seed: s.seed) }
      },
      "03-lenticular-card" => {
        t:      0.5,
        frame:  90,
        effect: ->(s) { Studio::Effects.lenticular(pitch: 7.5, parallax: 0.68, dispersion: 0.48, rib_sheen: 0.55, tilt: 0.30, substrate: :dark_foil, seed: s.seed) }
      },
      "04-holo-foil"       => {
        t:      0.75,
        frame:  135,
        effect: ->(s) { Studio::Effects.lenticular(pitch: 4.2, parallax: 0.48, dispersion: 0.82, rib_sheen: 0.50, tilt: 0.65, substrate: :dark_foil, seed: s.seed) }
      }
    }
    run_effect_sweep(slug: "55-lenticular-prism-study", variants:)
  end

  desc "Render 4-variant Cross-Stitch parameter sweep SVGs and 1080x1080 PNGs for 59-cross-stitch-study"
  task :verify_cross_stitch do
    variants = {
      "01-cross-stitch"     => {
        t:      0.0,
        frame:  0,
        effect: ->(s) { Studio::Effects.cross_stitch(seed: s.seed) }
      },
      "02-linen-aida"       => {
        t:      0.25,
        frame:  45,
        effect: ->(s) { Studio::Effects.cross_stitch(fabric: :linen, pitch: 9.5, relief: 0.78, weave: 0.72, aging: 0.30, seed: s.seed) }
      },
      "03-fine-needlepoint" => {
        t:      0.5,
        frame:  90,
        effect: ->(s) { Studio::Effects.cross_stitch(fabric: :ecru, pitch: 5.0, relief: 0.52, weave: 0.45, aging: 0.10, seed: s.seed) }
      },
      "04-midnight-sampler" => {
        t:      0.75,
        frame:  135,
        effect: ->(s) { Studio::Effects.cross_stitch(fabric: :navy, pitch: 8.0, relief: 0.72, weave: 0.62, aging: 0.22, seed: s.seed) }
      }
    }
    run_effect_sweep(slug: "59-cross-stitch-study", variants:)
  end

  desc "Render 4-variant Watercolor parameter sweep SVGs and 1080x1080 PNGs for 63-watercolor-wash-study"
  task :verify_watercolor do
    variants = {
      "01-watercolor"     => {
        t:      0.0,
        frame:  0,
        effect: ->(s) { Studio::Effects.watercolor(seed: s.seed) }
      },
      "02-wet-on-wet"     => {
        t:      0.25,
        frame:  45,
        effect: lambda { |s|
          Studio::Effects.watercolor(stock: :rough, pooling: 0.72, bloom: 0.82, granulation: 0.62, tooth: 0.65,
                                     aging: 0.24, seed: s.seed)
        }
      },
      "03-hot-press-wash" => {
        t:      0.5,
        frame:  90,
        effect: lambda { |s|
          Studio::Effects.watercolor(stock: :hot_press, pooling: 0.48, bloom: 0.22, granulation: 0.28, tooth: 0.22,
                                     aging: 0.10, seed: s.seed)
        }
      },
      "04-sumi-wash"      => {
        t:      0.75,
        frame:  135,
        effect: lambda { |s|
          Studio::Effects.watercolor(stock: :washi, pooling: 0.62, bloom: 0.58, granulation: 0.68, tooth: 0.58,
                                     aging: 0.28, boil: 4, seed: s.seed)
        }
      }
    }
    run_effect_sweep(slug: "63-watercolor-wash-study", variants:)
  end
end

task default: :list
