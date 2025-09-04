# frozen_string_literal: true

require 'active_record'

module Songbird
  class MigrationDiscoverer
    attr_reader :migrations_path

    def initialize(migrations_path = nil)
      @migrations_path = migrations_path || default_migrations_path
    end

    # Get all available migrations
    def load_all_migrations
      load_migration_files
    end

    # Load a specific migration class by version
    def load_migration_class(version)
      migration_info = find_migration_by_version_private(version)
      return nil unless migration_info

      # Load the migration file
      load migration_info[:filepath]
      
      # Get the migration class
      migration_info[:class_name].constantize
    end
    
    # Find migration info by version
    def find_migration_by_version(version)
      find_migration_by_version_private(version)
    end

    # Check if migrations directory exists
    def migrations_exist?
      Dir.exist?(@migrations_path)
    end

    # Get the path to migrations directory
    def migrations_path
      @migrations_path
    end

    private

    def default_migrations_path
      if defined?(Rails)
        # Use Rails' configured migrations paths - this is more accurate than hardcoding
        # Rails can have multiple migration paths and this gets the primary one
        ActiveRecord::Migrator.migrations_paths.first || Rails.root.join('db', 'migrate').to_s
      else
        File.join(Dir.pwd, 'db', 'migrate')
      end
    end

    def load_migration_files
      return [] unless migrations_exist?

      migration_files = Dir.glob(File.join(@migrations_path, '*.rb')).sort
      
      migration_files.map do |filepath|
        filename = File.basename(filepath, '.rb')
        version, name = extract_version_and_name(filename)
        
        next unless version

        {
          version: version,
          name: name,
          filename: filename,
          filepath: filepath,
          class_name: name.camelize
        }
      end.compact
    end

    def extract_version_and_name(filename)
      # Migration files follow pattern: YYYYMMDDHHMMSS_migration_name.rb
      if match = filename.match(/\A(\d{14})_(.+)\z/)
        version = match[1]
        name = match[2]
        [version, name]
      else
        [nil, nil]
      end
    end

    def find_migration_by_version_private(version)
      all_migrations = load_migration_files
      all_migrations.find { |m| m[:version] == version.to_s }
    end
  end
end