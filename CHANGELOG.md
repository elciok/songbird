# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.2.0] - 2026-11-19

### Changed
- Support Rails 8.0 and 8.1: `activerecord` and `railties` dependencies relaxed from `~> 7.0` to `>= 7.0, < 8.2`
- Relaxed the `sqlite3` development dependency to `>= 1.7` (Rails 8 requires sqlite3 2.x)

### Added
- `gemfiles/` with Gemfiles for testing against Rails 7.2, 8.0 and 8.1

## [0.1.0] - 2025-01-05

### Added
- Initial release of Songbird gem
- Generate SQL statements from Rails migrations without executing them
- Support for any ActiveRecord-compatible database
- Rake tasks: `db:migrate:sql[VERSION]` and `songbird:sql[VERSION]`
- Optional migrations path parameter for custom migration directories
- Usage instructions and recent migrations display when no version specified
- Database-agnostic schema_migrations INSERT statement generation using Rails APIs
- Comprehensive test suite with SQLite in-memory database for testing
- MIT license

### Features
- **SQL Interception**: Captures SQL at the connection execute level without database execution
- **Database Agnostic**: Works with any ActiveRecord-supported database (PostgreSQL, MySQL, SQLite, etc.)
- **Rails Integration**: Seamlessly integrates with existing Rails migration system
- **Schema Metadata**: Automatically generates proper `schema_migrations` INSERT statements
- **Clean Output**: Well-formatted SQL with helpful comments ready for manual execution
- **Migration Discovery**: Automatic discovery of Rails migration files using native Rails APIs

### Use Cases
- Migration timeouts in production environments
- Database review processes requiring DBA approval
- Complex migration debugging and analysis
- Manual schema change execution
- Migration SQL review and validation

[Unreleased]: https://github.com/elciok/songbird/compare/v0.2.0...HEAD
[0.2.0]: https://github.com/elciok/songbird/compare/v0.1.0...v0.2.0
[0.1.0]: https://github.com/elciok/songbird/releases/tag/v0.1.0