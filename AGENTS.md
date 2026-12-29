# AGENTS.md

## Running checks

- Use Ruby 3.4 or newer and run `bundle install` from the root. The gemspec sets the Ruby minimum.
- `bundle exec rake` runs the full RSpec suite. To focus, use `bundle exec rspec spec/acts_as_recursive_tree/builders/descendants_spec.rb:6` (omit `:6` for the whole file). Lint with `bundle exec rubocop`.
- To match test CI, use `BUNDLE_GEMFILE=gemfiles/ar_81.gemfile bundle install`, then `BUNDLE_GEMFILE=gemfiles/ar_81.gemfile bundle exec rake`. Substitute `ar_next.gemfile` for Rails `main`, which exercises the newer Arel API.
- Check the resolved ActiveRecord version before claiming 8.0 coverage: `gemfiles/ar_80.gemfile` uses `~> 8.0`, which also allows 8.1. Edit `Appraisals` and run `bundle exec appraisal generate` to update the checked-in Gemfiles; lockfiles are ignored.
- Specs boot ActiveRecord directly and recreate the shared `test.sqlite3` from `spec/db/schema.rb` on startup. Run suites serially in each checkout. Test models live in `spec/db/models.rb`; the suite needs no Rails app or PostgreSQL service.

## Where changes go

- `lib/acts_as_recursive_tree.rb` sets up Zeitwerk. The Railtie adds `ActsMacro` to `ActiveRecord::Base`; outside Rails, extend the model base with `ActsAsRecursiveTree::ActsMacro` as `spec/db/models.rb` does. `recursive_tree` (also `acts_as_tree`) installs the configured model concerns.
- Traversal methods in `lib/acts_as_recursive_tree/model.rb` delegate to the Arel builders in `lib/acts_as_recursive_tree/builders/`. Instance calls use the STI base class; class calls keep the receiving class. Builder specs check SQL shape; `spec/model/` checks query results.
- In `lib/acts_as_recursive_tree/builders/relation_builder.rb`, `opts.condition` restricts the recursive step; `opts.depth` filters the CTE results and does not cap recursion. The PostgreSQL 14+ `CYCLE` path is gated in `lib/acts_as_recursive_tree/config.rb` and is not exercised by the SQLite suite.
