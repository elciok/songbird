# 🐦 Songbird

Extract SQL statements from Rails migrations for manual review and execution. Perfect for debugging, review, or manual execution of schema changes.

## Requirements

- Ruby >= 3.1
- Rails (ActiveRecord / Railties) 7.0 through 8.1

## Installation

Add this line to your application's Gemfile:

```ruby
gem 'songbird'
```

And then execute:

```bash
$ bundle install
```

Or install it directly:

```bash
$ gem install songbird
```

## Usage

Songbird provides Rake tasks that integrate seamlessly with your Rails application to generate SQL for migrations.

### Basic Usage

Generate SQL for a specific migration:
```bash
rake db:migrate:sql[20241201000000]
```

Running the command without a version will show usage instructions and list your three most recent migrations for easy reference.

### Shortcut Commands

Songbird also provides a convenient shortcut command:

```bash
rake songbird:sql[20241201000000]    # Generate SQL for specific migration
```

### Output Format

The generated SQL includes helpful comments and proper formatting:

```sql
-- Generated SQL for pending Rails migrations
-- Generated at: 2024-12-01 10:30:00 UTC

-- Migration: 20241201000001 - Create users
-- File: 20241201000001_create_users.rb
CREATE TABLE "users" (id SERIAL PRIMARY KEY);
ALTER TABLE "users" ADD COLUMN "name" VARCHAR NOT NULL;

-- Update schema_migrations table:
INSERT INTO schema_migrations (version) VALUES ('20241201000001');

-- Migration: 20241201000002 - Add email to users
-- File: 20241201000002_add_email_to_users.rb
ALTER TABLE "users" ADD COLUMN "email" VARCHAR;

-- Update schema_migrations table:
INSERT INTO schema_migrations (version) VALUES ('20241201000002');
```

## Features

- ✅ **Database-Agnostic** - Works with any ActiveRecord-supported database
- ✅ **Rails Integration** - Works seamlessly with Rails migration system
- ✅ **Schema Metadata** - Automatically generates `schema_migrations` INSERT statements
- ✅ **Clean Output Format** - Properly commented SQL ready for database execution
- ✅ **Specific Migration Support** - Generate SQL for individual migrations by version
- ✅ **Complete Migration Support** - Supports all Rails migration operations by intercepting at the SQL level

## Use Cases

### Migration Timeouts
When Rails migrations timeout in production due to long-running operations, they can leave migrations in an incomplete state that requires manual intervention. With Songbird:

1. Run `rake db:migrate:sql[specific_migration_version]` for the failed migration
2. Execute the generated SQL manually in your database
3. Resume normal Rails migrations

### Database Review Process
For organizations requiring DBA approval of schema changes:

1. Generate SQL using Songbird
2. Submit SQL for review
3. Execute approved SQL manually
4. Update `schema_migrations` table

### Complex Migration Debugging
Debug migration issues by reviewing the generated SQL before execution:

1. Generate SQL to understand what operations will be performed
2. Identify potential issues (missing indexes, constraint violations, etc.)
3. Modify migrations as needed


## Development

After checking out the repo, run `bin/setup` to install dependencies. Then, run `rake spec` to run the tests. To run the tests against a specific Rails version, use one of the Gemfiles in `gemfiles/`:

```bash
$ BUNDLE_GEMFILE=gemfiles/rails_8_0.gemfile bundle install
$ BUNDLE_GEMFILE=gemfiles/rails_8_0.gemfile bundle exec rspec
```

You can also run `bin/console` for an interactive prompt that will allow you to experiment.

To install this gem onto your local machine, run `bundle exec rake install`. To release a new version, update the version number in `version.rb`, and then run `bundle exec rake release`, which will create a git tag for the version, push git commits and the created tag, and push the `.gem` file to [rubygems.org](https://rubygems.org).

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).

## Contributing

Bug reports and pull requests are welcome on GitHub at https://github.com/elciok/songbird.
