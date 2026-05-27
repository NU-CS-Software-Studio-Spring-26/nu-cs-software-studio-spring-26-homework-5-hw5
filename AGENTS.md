# AGENTS.md

Guidance for AI coding agents working in this Rails todo app. Keep edits aligned with the patterns below.

## 1. Stack
- **Rails 8.1.3** on **Ruby 3.4.1** (Gemfile, .ruby-version)
- **Database:** SQLite 3, multi-database in production (primary, cache, queue, cable) — config/database.yml
- **Web server:** Puma (Gemfile)
- **Asset pipeline:** Propshaft + Importmap — no JS bundler, no `package.json` (Gemfile)
- **Frontend:** Hotwire (Turbo + Stimulus), ERB views, Jbuilder for JSON responses (Gemfile, app/views/todos/_todo.json.jbuilder)
- **Tests:** Rails Minitest (`test/`) with Capybara + Selenium for system tests (Gemfile, test/application_system_test_case.rb)
- **Background jobs / cache / cable:** Solid Queue, Solid Cache, Solid Cable — all DB-backed (Gemfile)
- **Lint / security:** `rubocop-rails-omakase`, Brakeman (Gemfile, .rubocop.yml)
- **Deploy:** Kamal + Thruster (Gemfile)

## 2. Commands
- Setup: `bin/setup --skip-server`
- Run dev server: `bin/dev`
- Run tests: `bin/rails test`
- Run system tests: `bin/rails test:system`
- Run migrations: `bin/rails db:migrate`
- Lint: `bin/rubocop`
- Security scan: `bin/brakeman`

## 3. Conventions
- **Routing:** Use RESTful `resources :<name>` in `config/routes.rb`; add custom routes explicitly.
- **Controllers:** Use standard RESTful actions, shared record lookup via `before_action`, and private strong parameter methods.
- **Strong params:** This Rails 8 app uses `params.expect(...)`; do not replace it with raw params.
- **Responses:** Write actions should preserve the existing `respond_to` pattern for HTML and JSON unless intentionally changing response behavior.
- **Views:** Keep resource views in `app/views/<resource>/`; use underscored partials such as `_form.html.erb` and `_todo.html.erb`.
- **Forms:** Use `form_with(model: <record>)` and keep validation errors rendered inline above fields.
- **Models:** Keep models thin and inherit from `ApplicationRecord`.
- **Schema:** Change schema through migrations in `db/migrate/`; let `db/schema.rb` be generated.

## 4. Don'ts
1. **Don't edit `db/schema.rb` by hand.** Add a migration instead.
2. **Don't bypass strong params.** Never pass raw `params[:todo]` directly into `Todo.new` or `.update`.
3. **Don't introduce a JS bundler or `package.json`.** The app uses Importmap and Propshaft.
4. **Don't commit secrets.** Keep `.env*`, credential keys, and local database files out of source control.
5. **Don't add Redis or Sidekiq.** Jobs, cache, and cable already use the Solid* gems.
6. **Don't remove existing HTML/JSON response branches** unless the assignment specifically requires changing response behavior.
