# frozen_string_literal: true

require 'songbird'

namespace :db do
  namespace :migrate do
    desc 'Generate SQL for migrations'
    task :sql, [:version, :migrations_path] => :environment do |task, args|
      begin
        # Create SQL generator
        generator = Songbird::SQLGenerator.new(
          migrations_path: args[:migrations_path]
        )

        version = args[:version]

        sql_output = generator.process(
          version: version,
          output_format: :commented
        )

        puts sql_output

      rescue => e
        puts "Error generating migration SQL: #{e.message}"
        puts e.backtrace.first(5).join("\n") if ENV['DEBUG']
        exit 1
      end
    end


  end
end

# Add helpful shortcuts
namespace :songbird do
  desc 'Show SQL commands for migrations (shortcut)'
  task :sql, [:version, :migrations_path] => 'db:migrate:sql'


end
