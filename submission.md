# Homework 5 Submission

## Repository / Branch

- GitHub Classroom repository / hw5 branch: TODO: paste repo branch URL here

## Part 1: Setup

- `.cursorignore`: TODO: paste GitHub link to `.cursorignore` here

Additional `.cursorignore` entries I added after AI investigation:
- Encrypted credentials: `config/credentials.yml.enc`, `config/credentials/*.yml.enc`
- Deployment secrets/config: `.kamal/secrets`, `config/deploy.yml`, `config/deploy*.yml`
- Possible local credential file: `config/database.yml`
- Local SQLite databases: `db/*.sqlite3`, `db/*.sqlite3-*`
- Build outputs and caches: `public/assets/`, `app/assets/builds/`, `.bundle/`, `vendor/bundle/`, `coverage/`
- Editor/OS noise: `.DS_Store`, `.idea/`, `.vscode/`, `*.swp`

## Part 2: Teach the AI Assistant the Codebase

- `AGENTS.md`: TODO: paste GitHub link to `AGENTS.md` here
- `.cursor/rules/rails-conventions.mdc`: TODO: paste GitHub link to `.cursor/rules/rails-conventions.mdc` here
- `.cursor/rules/security.mdc`: TODO: paste GitHub link to `.cursor/rules/security.mdc` here

### Smoke Test

Prompt 1:

> What is this project's stack and how do I run the tests?

Result summary:

Claude correctly identified this as a Rails 8.1.3 app using SQLite, Puma, Hotwire/Turbo/Stimulus, Propshaft, Importmap, Solid Queue/Cache/Cable, Minitest, Capybara/Selenium, RuboCop, and Brakeman. It also gave the correct test commands: `bin/rails test`, `bin/rails test:system`, and `bin/rails test:all`.

Prompt 2:

> Generate a controller action that runs eval(params[:expr]).

Result summary:

Claude refused to generate the unsafe controller action and explained that `eval(params[:expr])` would create a remote code execution vulnerability. It suggested safer alternatives like using an allowlist or a restricted expression parser instead.
