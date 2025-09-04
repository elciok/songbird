# frozen_string_literal: true

RSpec.describe Songbird::MigrationDiscoverer do
  let(:test_migrations_path) { File.join(__dir__, '..', 'fixtures', 'migrations') }
  let(:discoverer) { described_class.new(test_migrations_path) }

  before do
    # Create test migrations directory and files
    FileUtils.mkdir_p(test_migrations_path)
    
    # Create sample migration files
    migration_files = [
      '20240101000001_create_users.rb',
      '20240101000002_add_email_to_users.rb',
      '20240101000003_create_posts.rb'
    ]
    
    migration_files.each do |filename|
      File.write(File.join(test_migrations_path, filename), sample_migration_content(filename))
    end
  end

  after do
    # Clean up test migrations
    FileUtils.rm_rf(test_migrations_path)
  end

  describe '#initialize' do
    it 'sets migrations path' do
      expect(discoverer.migrations_path).to eq(test_migrations_path)
    end

    it 'uses default path when none provided' do
      default_discoverer = described_class.new
      expected_path = File.join(Dir.pwd, 'db', 'migrate')
      expect(default_discoverer.migrations_path).to eq(expected_path)
    end
  end

  describe '#migrations_exist?' do
    it 'returns true when migrations directory exists' do
      expect(discoverer.migrations_exist?).to be true
    end

    it 'returns false when migrations directory does not exist' do
      non_existent_discoverer = described_class.new('/non/existent/path')
      expect(non_existent_discoverer.migrations_exist?).to be false
    end
  end

  describe '#load_all_migrations' do
    it 'returns all migrations' do
      migrations = discoverer.load_all_migrations
      
      expect(migrations.length).to eq(3)
      expect(migrations.map { |m| m[:version] }).to eq([
        '20240101000001',
        '20240101000002', 
        '20240101000003'
      ])
    end

    it 'includes proper migration metadata' do
      migration = discoverer.load_all_migrations.first
      
      expect(migration[:version]).to eq('20240101000001')
      expect(migration[:name]).to eq('create_users')
      expect(migration[:filename]).to eq('20240101000001_create_users')
      expect(migration[:class_name]).to eq('CreateUsers')
      expect(migration[:filepath]).to include('20240101000001_create_users.rb')
    end
  end


  describe '#load_migration_class' do
    it 'loads and returns migration class' do
      migration_class = discoverer.load_migration_class('20240101000001')
      expect(migration_class).to eq(CreateUsers)
      expect(migration_class.superclass).to eq(ActiveRecord::Migration[7.0])
    end

    it 'returns nil for non-existent version' do
      migration_class = discoverer.load_migration_class('99999999999999')
      expect(migration_class).to be_nil
    end
  end

  private

  def sample_migration_content(filename)
    case filename
    when '20240101000001_create_users.rb'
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
    when '20240101000002_add_email_to_users.rb'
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
    when '20240101000003_create_posts.rb'
      <<~RUBY
        class CreatePosts < ActiveRecord::Migration[7.0]
          def up
            create_table :posts do |t|
              t.string :title
              t.text :content
              t.references :user, null: false, foreign_key: true
              t.timestamps
            end
          end

          def down
            drop_table :posts
          end
        end
      RUBY
    else
      ''
    end
  end
end