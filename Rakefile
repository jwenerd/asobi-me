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

namespace :effects do
  desc "Render 4-variant Paper parameter sweep SVGs and 1080x1080 PNGs for 39-paper-canvas-study"
  task :verify_paper do
    require "fileutils"
    require "json"

    sketch_path = File.join(Studio::SKETCHES_DIR, "39-paper-canvas-study", "sketch.rb")
    sweep_dir = File.join(Studio::EXPORTS_DIR, "39-paper-canvas-study", "sweep")
    FileUtils.mkdir_p(sweep_dir)

    previous_live = ENV.fetch("ASOBI_LIVE", nil)
    ENV["ASOBI_LIVE"] = "0"
    Studio::Sketch.reset_stage!
    reel = Asobi::Sketch.evaluate(sketch_path)
    raise "Sketch error in #{sketch_path}: #{reel['error']}" if reel.is_a?(Hash) && reel["error"]

    shown = Asobi::Sketch.shown
    raise "Sketch #{sketch_path} did not call `show`" unless shown

    stage = Studio::Sketch.last_stage
    art = shown.thing.respond_to?(:at) ? shown.thing.at(0.0) : shown.thing
    svg_opts = { on: shown.on, paper: shown.paper, grain: shown.grain }.compact
    base_svg = Asobi::SVG.document(art, **svg_opts)

    variants = {
      "01-fresh"      => { discoloration: 0.0, crumple: 0.0, grain: 0.35 },
      "02-discolored" => { discoloration: 0.85, crumple: 0.0, grain: 0.40 },
      "03-crumpled"   => { discoloration: 0.10, crumple: 0.85, grain: 0.35 },
      "04-combined"   => { discoloration: 0.65, crumple: 0.65, grain: 0.45 }
    }

    rasterize_jobs = variants.map do |name, params|
      effect = Studio::Effects.paper(stock: :cream, seed: stage.seed, **params)
      composited = Studio::Effects::SvgCompositor.apply(base_svg, effect, t: 0.0, frame: 0)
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
end

task default: :list
