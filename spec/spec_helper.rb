# frozen_string_literal: true

require "songbird"
require "active_record"
require "fileutils"

# Configure ActiveRecord for testing (minimal setup)
ActiveRecord::Base.establish_connection(adapter: 'sqlite3', database: ':memory:')

RSpec.configure do |config|
  # Enable flags like --only-failures and --next-failure
  config.example_status_persistence_file_path = ".rspec_status"

  # Disable RSpec exposing methods globally on `Module` and `main`
  config.disable_monkey_patching!

  config.expect_with :rspec do |c|
    c.syntax = :expect
  end

  # Clean up test fixtures after each test
  config.after(:each) do
    # Clear any constants that were created during tests
    if defined?(CreateUsers)
      Object.send(:remove_const, :CreateUsers)
    end
    if defined?(AddEmailToUsers)
      Object.send(:remove_const, :AddEmailToUsers)
    end
    if defined?(CreatePosts)
      Object.send(:remove_const, :CreatePosts)
    end
  end
end
