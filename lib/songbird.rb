# frozen_string_literal: true

require_relative "songbird/version"
require_relative "songbird/migration_discoverer"
require_relative "songbird/sql_generator"

if defined?(Rails)
  require_relative "songbird/railtie"
end

module Songbird
  class Error < StandardError; end
  
  # Main entry point for the gem
  def self.generate_sql(version: nil, migrations_path: nil, output_format: :raw)
    generator = SQLGenerator.new(
      migrations_path: migrations_path
    )
    
    generator.process(
      version: version,
      output_format: output_format
    )
  end
  
end
