# frozen_string_literal: true

require_relative "lib/songbird/version"

Gem::Specification.new do |spec|
  spec.name = "songbird"
  spec.version = Songbird::VERSION
  spec.authors = ["Elcio Nakashima"]
  spec.email = ["elciok@gmail.com"]

  spec.summary = "Extract SQL statements from Rails migrations for manual review and execution."
  spec.description = "Extract SQL statements from Rails migrations for manual review and execution. Perfect for debugging, review, or manual execution of schema changes."
  spec.homepage = "https://github.com/elciok/songbird"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.1.0"

  # spec.metadata["allowed_push_host"] = "TODO: Set to your gem server 'https://example.com'"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "https://github.com/elciok/songbird"
  spec.metadata["changelog_uri"] = "https://github.com/elciok/songbird/blob/main/CHANGELOG.md"

  # Specify which files should be added to the gem when it is released.
  # The `git ls-files -z` loads the files in the RubyGem that have been added into git.
  gemspec = File.basename(__FILE__)
  spec.files = IO.popen(%w[git ls-files -z], chdir: __dir__, err: IO::NULL) do |ls|
    ls.readlines("\x0", chomp: true).reject do |f|
      (f == gemspec) ||
        f.start_with?(*%w[bin/ test/ spec/ features/ .git appveyor Gemfile]) ||
        f.end_with?('.gem')
    end
  end
  spec.bindir = "exe"
  spec.executables = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ["lib"]

  # Runtime dependencies
  spec.add_dependency "activerecord", ">= 7.0", "< 8.2"
  spec.add_dependency "railties", ">= 7.0", "< 8.2"

  # Development dependencies
  spec.add_development_dependency "sqlite3", ">= 1.7"

  # For more information and examples about making a new gem, check out our
  # guide at: https://bundler.io/guides/creating_gem.html
end
