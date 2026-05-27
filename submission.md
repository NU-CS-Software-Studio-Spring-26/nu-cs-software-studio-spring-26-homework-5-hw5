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

## Part 3: Various-Mode Prompting

### Ask Mode Investigation

Behavior chosen: how the todo create form posts and renders errors.

Prompt used:

> Where in this codebase is the behavior for how the todo create form posts and renders errors currently implemented? Cite the exact files and line numbers. Do not propose changes.

Claude/Codex result:

- `config/routes.rb:2` defines `resources :todos`, which routes `POST /todos` to `TodosController#create`.
- `app/views/todos/new.html.erb:5` renders the shared form partial with `@todo`.
- `app/views/todos/_form.html.erb:1` uses `form_with(model: todo)`, which posts a new todo to `/todos`.
- `app/views/todos/_form.html.erb:2-12` renders validation errors if `todo.errors.any?`.
- `app/views/todos/_form.html.erb:15-20` contains the description field and submit button.
- `app/controllers/todos_controller.rb:23-35` implements the `create` action.
- `app/controllers/todos_controller.rb:31-32` re-renders `new` or returns JSON errors when save fails.
- `app/controllers/todos_controller.rb:74-75` defines `todo_params`, allowing only `description`.
- `app/models/todo.rb:1-2` defines the `Todo` model, which currently has no validations.

Verification:

I opened the files myself with line numbers and confirmed the cited paths and line numbers are real. The only nuance is that the form has error-rendering code, but the current `Todo` model has no validations, so normal user input may not trigger that branch yet.

### Plan Mode

Prompt used:

> I want to change the todo create behavior so that todos cannot be created with a blank description, and the existing form error-rendering path shows the validation error. Propose a plan as a numbered list of changes, including files to edit, new tests to add, and whether any migration is needed. Do not write code.

Plan received:

1. Add `validates :description, presence: true` to `app/models/todo.rb`.
2. Do not add a migration because the `description` column already exists and this is an app-level validation change.
3. Keep the existing controller, route, and form code because `TodosController#create` already re-renders `new` with status 422 when `@todo.save` fails.
4. Keep the existing error UI in `app/views/todos/_form.html.erb` because it already displays `todo.errors`.
5. Add model tests in `test/models/todo_test.rb` for blank, whitespace-only, and valid descriptions.
6. Add controller tests in `test/controllers/todos_controller_test.rb` to confirm blank creates fail for HTML and JSON.
7. Run `bin/rails test test/models/todo_test.rb`, `bin/rails test test/controllers/todos_controller_test.rb`, and then `bin/rails test`.

My edits to the plan:

- I narrowed the Agent Mode implementation to the smallest useful slice: only the model validation and model tests.
- I postponed the controller tests because they are a second slice and not necessary for the small Agent Mode exercise.
- I agreed with the plan that no migration is needed because the existing `description` column already exists.

### Agent Mode

Small slice chosen from the plan:

Add only the model validation and model tests for blank/whitespace todo descriptions.

Prompt used:

> Implement only this small slice from the plan:
>
> Add an app-level validation so Todo requires a non-blank description, and add model tests for this behavior.
>
> Files you may touch:
> - app/models/todo.rb
> - test/models/todo_test.rb
>
> Do not edit controllers, routes, views, migrations, schema, fixtures, or any other files.
>
> Expected behavior:
> - Todo.new(description: "").valid? should be false.
> - Todo.new(description: "   ").valid? should be false.
> - Todo.new(description: "buy milk").valid? should be true.
> - The description errors should include "can't be blank".
>
> After editing, run:
> bin/rails test test/models/todo_test.rb

Commit:

- `d09d168` — `Require todo descriptions`

Test output:

```text
Running 3 tests in a single process (parallelization threshold is 50)
Run options: --seed 30864

# Running:

...

Finished in 0.013804s, 217.3283 runs/s, 507.0994 assertions/s.
3 runs, 7 assertions, 0 failures, 0 errors, 0 skips

```

### Bad → Good Prompt Rewrite

Bad prompt:

> fix the bug in todos

Good prompt:

> Context: The relevant files are `app/models/todo.rb`, `test/models/todo_test.rb`, `app/controllers/todos_controller.rb`, and `app/views/todos/_form.html.erb`. The todo form already has an error-rendering block, and `TodosController#create` already re-renders `new` with status 422 when `@todo.save` fails.
>
> Task: Add an app-level validation so a todo cannot be created with a blank or whitespace-only description.
>
> Expected vs. actual: Expected behavior is that submitting a blank description should fail validation and show an error message like "Description can't be blank." Actual behavior is that the `Todo` model currently has no validations, so blank todos can be saved and the form's error-rendering path is not normally triggered.
>
> Constraints: Only touch `app/models/todo.rb` and model tests unless absolutely necessary. Do not add gems, do not edit `db/schema.rb` manually, do not add a migration for this small app-level validation, and follow the existing Rails/Minitest style.
>
> Done when: `Todo.new(description: "").valid?` is false, `Todo.new(description: "   ").valid?` is false, `Todo.new(description: "buy milk").valid?` is true, the description error includes "can't be blank", and `bin/rails test test/models/todo_test.rb` passes.
