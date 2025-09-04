# frozen_string_literal: true

RSpec.describe Songbird::SQLGenerator do
  let(:test_migrations_path) { File.join(__dir__, '..', 'fixtures', 'migrations') }
  let(:generator) { described_class.new(migrations_path: test_migrations_path) }

  before do
    # Create test migrations directory and files
    FileUtils.mkdir_p(test_migrations_path)

    # Create sample migration files
    migration_files = {
      '20240101000001_create_users.rb' => create_users_migration,
      '20240101000002_add_email_to_users.rb' => add_email_migration
    }

    migration_files.each do |filename, content|
      File.write(File.join(test_migrations_path, filename), content)
    end
  end

  after do
    # Clean up test migrations
    FileUtils.rm_rf(test_migrations_path)
  end

  describe '#initialize' do
    it 'creates discoverer' do
      expect(generator.discoverer).to be_a(Songbird::MigrationDiscoverer)
    end
  end

  describe '#process' do
    it 'raises error when migrations directory does not exist' do
      bad_generator = described_class.new(migrations_path: '/non/existent/path')

      expect {
        bad_generator.process
      }.to raise_error(/Migrations directory not found/)
    end

    it 'returns message when migration not found' do
      result = generator.process(version: '20240101999999')
      expect(result).to eq("-- Migration 20240101999999 not found")
    end

    it 'shows usage message with recent migrations when no version specified' do
      result = generator.process
      expect(result).to include('Usage: rake db:migrate:sql[VERSION]')
      expect(result).to include('Example: rake db:migrate:sql[20241201000001]')
      expect(result).to include('Recent migrations:')
      expect(result).to include('20240101000002 - Add Email To Users')
      expect(result).to include('20240101000001 - Create Users')
    end

    it 'attempts to generate SQL for specific migration' do
      result = generator.process(version: '20240101000002')
      # Should generate SQL for the migration and schema_migrations insert
      expect(result).to include('ALTER TABLE')
      expect(result).to include('email_verified')
      expect(result).to include("INSERT INTO")
      expect(result).to include("schema_migrations")
      expect(result).to include("20240101000002")
    end

    context 'with commented output format' do
      it 'shows usage message with recent migrations when no version specified' do
        result = generator.process(output_format: :commented)

        expect(result).to include('Usage: rake db:migrate:sql[VERSION]')
        expect(result).to include('Example: rake db:migrate:sql[20241201000001]')
        expect(result).to include('Recent migrations:')
      end
    end

  end

  describe '#generate_migration_sql' do
    let(:migration_info) do
      {
        version: '20240101000001',
        name: 'create_users',
        filename: '20240101000001_create_users',
        filepath: File.join(test_migrations_path, '20240101000001_create_users.rb'),
        class_name: 'CreateUsers'
      }
    end

    it 'generates correct SQL for a single migration' do
      sql = generator.generate_migration_sql(migration_info)

      # Should generate CREATE TABLE SQL for users table
      expect(sql).to eq(%{CREATE TABLE "users" ("id" integer PRIMARY KEY AUTOINCREMENT NOT NULL, "name" varchar, "email" varchar, "created_at" datetime(6) NOT NULL, "updated_at" datetime(6) NOT NULL);})
    end

    it 'handles migration loading errors gracefully' do
      bad_migration_info = migration_info.merge(
        filepath: '/non/existent/migration.rb',
        version: '99999999999999'
      )

      sql = generator.generate_migration_sql(bad_migration_info)
      expect(sql).to include('-- ERROR: Could not load migration class')
    end
  end

  describe '#generate_schema_migration_sql' do
    it 'generates INSERT statement' do
      sql = generator.generate_schema_migration_sql('20240101000001')
      # Check that it generates a proper INSERT statement (format may vary by database)
      expect(sql).to include("INSERT INTO")
      expect(sql).to include("schema_migrations")
      expect(sql).to include("version")
      expect(sql).to include("20240101000001")
    end
  end


  private

  def create_users_migration
    <<~RUBY
      class CreateUsers < ActiveRecord::Migration[7.0]
        def up
          create_table :users do |t|
            t.string :name
            t.string :email
            t.timestamps
          end
        end

        def down
          drop_table :users
        end
      end
    RUBY
  end

  def add_email_migration
    <<~RUBY
      class AddEmailToUsers < ActiveRecord::Migration[7.0]
        def up
          add_column :users, :email_verified, :boolean, default: false
        end

        def down
          remove_column :users, :email_verified
        end
      end
    RUBY
  end
end
