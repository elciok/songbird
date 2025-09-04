# frozen_string_literal: true

require 'delegate'
require 'ostruct'
require 'logger'
require_relative 'migration_discoverer'

module Songbird
  class SQLGenerator
    attr_reader :discoverer

    def initialize(migrations_path: nil)
      @discoverer = MigrationDiscoverer.new(migrations_path)
    end

    # Process migration request - generate SQL for a specific migration or show usage
    def process(version: nil, output_format: :raw)
      unless @discoverer.migrations_exist?
        raise "Migrations directory not found: #{@discoverer.migrations_path}"
      end

      if version
        # Generate SQL for specific migration
        migration_info = @discoverer.find_migration_by_version(version)
        if migration_info.nil?
          return "-- Migration #{version} not found"
        end

        migration_sql = generate_migration_sql(migration_info)
        schema_sql = generate_schema_migration_sql(migration_info[:version])
        sql_statement = format_migration_block(migration_info, migration_sql, schema_sql, output_format)

        case output_format
        when :commented
          format_with_comments([sql_statement])
        else
          sql_statement
        end
      else
        # Show usage with recent migrations when no version specified
        recent_migrations = @discoverer.load_all_migrations.last(3)

        usage_text = <<~USAGE
          -- Songbird: Generate SQL for Rails migrations
          --
          -- Usage: rake db:migrate:sql[VERSION]
          -- Example: rake db:migrate:sql[20241201000001]
          --
          -- This will generate the SQL commands for the specified migration
          -- that you can execute manually in your database.
        USAGE

        if recent_migrations.any?
          usage_text += "\n-- Recent migrations:\n"
          recent_migrations.reverse.each do |migration|
            name = humanize_migration_name(migration[:name])
            usage_text += "-- #{migration[:version]} - #{name}\n"
          end
        end

        return usage_text
      end
    end

    # Generate SQL for a single migration
    def generate_migration_sql(migration_info)
      begin
        migration_class = @discoverer.load_migration_class(migration_info[:version])

        if migration_class.nil?
          return "-- ERROR: Could not load migration class for #{migration_info[:version]}"
        end

        # Intercept SQL at the connection execute level
        captured_sql = []
        connection = ActiveRecord::Base.connection

        # Store original execute method
        original_execute = connection.method(:execute)

        # Override execute to capture SQL
        connection.define_singleton_method(:execute) do |sql, name = nil|
          captured_sql << sql.to_s
          # Return empty result to prevent actual execution
          ActiveRecord::Result.new([], [])
        end

        # Suppress Rails migration logging
        original_verbose = ActiveRecord::Migration.verbose
        original_logger = ActiveRecord::Base.logger

        ActiveRecord::Migration.verbose = false
        ActiveRecord::Base.logger = Logger.new(IO::NULL)

        # Run the migration to generate SQL
        migration_instance = migration_class.new
        migration_instance.migrate(:up)

        # Format captured SQL
        if captured_sql.empty?
          "-- No SQL statements captured for migration #{migration_info[:version]}"
        else
          captured_sql.map { |sql| format_sql_statement(sql) }.join("\n")
        end

      rescue => e
        "-- ERROR in migration #{migration_info[:version]}: #{e.message}"
      ensure
        # Restore original execute method and logging
        if connection && original_execute
          connection.define_singleton_method(:execute, original_execute)
        end

        if defined?(original_verbose)
          ActiveRecord::Migration.verbose = original_verbose
        end

        if defined?(original_logger)
          ActiveRecord::Base.logger = original_logger
        end
      end
    end

    # Generate the schema_migrations INSERT statement
    def generate_schema_migration_sql(version)
      result_sql = nil
      if defined?(ActiveRecord::SchemaMigration)
        begin
          # Create SchemaMigration instance with connection pool
          pool = ActiveRecord::Tasks::DatabaseTasks.migration_connection_pool
          schema_migration = ActiveRecord::SchemaMigration.new(pool)

          # Use the instance's arel_table and replicate Rails' create_version logic
          arel_table = schema_migration.arel_table
          insert_manager = Arel::InsertManager.new(arel_table)
          insert_manager.insert(arel_table[schema_migration.primary_key] => version)
          result_sql = insert_manager.to_sql
        rescue => e
          puts "-- Using default INSERT command after error generating schema migration SQL: #{e.message}."
          result_sql = nil
        end
      else
        result_sql = nil
      end
      if result_sql.nil?
        # Fallback
        result_sql = "INSERT INTO schema_migrations (version) VALUES ('#{version}')"
      end
      result_sql
    end


    private

    def format_sql_statement(sql)
      # Clean up and format SQL statement
      formatted = sql.to_s.strip
      formatted = formatted.gsub(/\s+/, ' ') # Normalize whitespace
      formatted += ';' unless formatted.end_with?(';')
      formatted
    end

    def format_migration_block(migration_info, migration_sql, schema_sql, format)
      case format
      when :commented
        [
          "-- Migration: #{migration_info[:version]} - #{migration_info[:name].humanize}",
          "-- File: #{migration_info[:filename]}.rb",
          migration_sql,
          "",
          "-- Update schema_migrations table:",
          "#{schema_sql};"
        ].join("\n")
      else
        [
          migration_sql,
          "#{schema_sql};"
        ].join("\n")
      end
    end

    def format_with_comments(sql_statements)
      [
        "-- Generated SQL for pending Rails migrations",
        "-- Generated at: #{Time.current}",
        "",
        sql_statements.join("\n\n")
      ].join("\n")
    end

    def humanize_migration_name(name)
      # Convert migration name from snake_case to human readable
      name.tr('_', ' ').split.map(&:capitalize).join(' ')
    end

  end
end
