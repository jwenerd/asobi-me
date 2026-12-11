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

task default: :list
