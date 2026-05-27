# Homework 5 Submission

## Repository / Branch

- GitHub Classroom repository / hw5 branch: https://github.com/NU-CS-Software-Studio-Spring-26/homework-5-iane884/tree/hw5

## Part 1: Setup

- `.cursorignore`: https://github.com/NU-CS-Software-Studio-Spring-26/homework-5-iane884/blob/hw5/.cursorignore

Additional `.cursorignore` entries I added after AI investigation:
- Encrypted credentials: `config/credentials.yml.enc`, `config/credentials/*.yml.enc`
- Deployment secrets/config: `.kamal/secrets`, `config/deploy.yml`, `config/deploy*.yml`
- Possible local credential file: `config/database.yml`
- Local SQLite databases: `db/*.sqlite3`, `db/*.sqlite3-*`
- Build outputs and caches: `public/assets/`, `app/assets/builds/`, `.bundle/`, `vendor/bundle/`, `coverage/`
- Editor/OS noise: `.DS_Store`, `.idea/`, `.vscode/`, `*.swp`

## Part 2: Teach the AI Assistant the Codebase

- `AGENTS.md`: https://github.com/NU-CS-Software-Studio-Spring-26/homework-5-iane884/blob/hw5/AGENTS.md
- `.cursor/rules/rails-conventions.mdc`: https://github.com/NU-CS-Software-Studio-Spring-26/homework-5-iane884/blob/hw5/.cursor/rules/rails-conventions.mdc
- `.cursor/rules/security.mdc`: https://github.com/NU-CS-Software-Studio-Spring-26/homework-5-iane884/blob/hw5/.cursor/rules/security.mdc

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

## Part 4: Turbo Streams Discovery

### My explanation of Turbo Streams

A Turbo Stream is a Rails/Hotwire response that sends a small HTML fragment wrapped in `<turbo-stream>` tags instead of sending back a full page. A normal HTML response has MIME type `text/html` and usually causes a navigation, redirect, or full page render. A Turbo Stream response has MIME type `text/vnd.turbo-stream.html` and lets Turbo patch a specific part of the current page without reloading everything.

In a controller, the usual Rails pattern is to use `respond_to` with a `format.turbo_stream` branch. For example, an action like `toggle_priority` could include `format.turbo_stream`, which would render a matching template named `app/views/todos/toggle_priority.turbo_stream.erb`.

The seven Turbo Stream actions are:
- `append`: add content to the end of a target, like adding a new todo to the bottom of the list.
- `prepend`: add content to the beginning of a target, like putting the newest todo at the top.
- `replace`: replace the entire target element, like swapping out the whole todo row after an update.
- `update`: replace only the target element's inner content, like changing just a todo description.
- `remove`: remove a target element, like deleting a todo row from the page.
- `before`: insert content before a target, like adding a divider before a todo.
- `after`: insert content after a target, like adding a subtask row after a todo.

One important distinction I learned is that `replace` swaps the target element itself, while `update` only changes the target's children.

### Existing Turbo Streams in this app

Prompt used:

> Are there any existing Turbo Streams responses in this project? Cite files and line numbers, or say "none" explicitly. Do not edit files.

Result:

Claude found none. There are no `format.turbo_stream` branches, no `render turbo_stream:` calls, no `turbo_stream.*` helpers in views, and no `*.turbo_stream.erb` templates under `app/`.

### Where the high-priority Turbo Stream would go

Prompt used:

> Where would I add format.turbo_stream for a Todo#toggle_priority action, and where would the matching .turbo_stream.erb view live? Cite the directories/files in this repo. Do not edit files.

Result:

The controller action should be added in `app/controllers/todos_controller.rb`, and `:toggle_priority` should be included in the `before_action :set_todo` list because it operates on one todo. The matching Turbo Stream template should live at `app/views/todos/toggle_priority.turbo_stream.erb`.

The route should be a member route under `resources :todos`, something like `patch :toggle_priority`, because the action updates one specific todo.

### Part 4 Acceptance Criteria

Story:

As a todo app user, I want to mark a todo as high priority without reloading the page so that I can quickly organize my most important tasks.

Acceptance criteria:

- Each todo has a `high_priority` boolean attribute.
- On the todos index page, each todo row shows a visible priority toggle.
- The toggle clearly shows the current priority state, such as a filled/empty star, flag, or text button.
- Clicking the toggle flips the todo's priority state.
- The toggle request responds with a Turbo Stream response, not a full HTML page reload.
- The Turbo Stream updates only the relevant todo row or priority toggle, not the whole page.
- In the browser Network tab, the request `Accept` header includes `text/vnd.turbo-stream.html`.
- In the browser Network tab, the response `Content-Type` is `text/vnd.turbo-stream.html`.
- At least one automated test proves the toggle responds as a Turbo Stream.

### Part 4 Implementation Plan

Final plan from Plan Mode, with my edits:

1. Migration + model attribute
   - Generate a migration to add `high_priority:boolean` to todos.
   - Edit the migration so the column uses `default: false, null: false`.
   - Run `bin/rails db:migrate`.
   - Commit the migration and generated `db/schema.rb`.
   - Add a model test proving `high_priority` defaults to false.
   - Do not add `high_priority` to `todo_params`, because the toggle should be the only way to change it.

2. Route + controller action
   - Add a member route under `resources :todos`: `patch :toggle_priority`.
   - Add `toggle_priority` to the `before_action :set_todo` list.
   - Add a `toggle_priority` action in `app/controllers/todos_controller.rb`.
   - The action should flip `@todo.high_priority` and respond to both `format.turbo_stream` and `format.html`.
   - Use `PATCH`, not `POST`, because this updates an existing todo.
   - Do not disable CSRF or bypass Rails security behavior.

3. Turbo Stream view + toggle button + test
   - Add `app/views/todos/toggle_priority.turbo_stream.erb`.
   - Use `turbo_stream.replace @todo` so only the todo row updates.
   - Add a visible toggle button in `app/views/todos/_todo.html.erb`.
   - Use `button_to`, not `link_to ..., method: :patch`, because `button_to` creates a real form that works cleanly with Turbo.
   - Add a controller test that sends `Accept: text/vnd.turbo-stream.html`.
   - Assert the response media type is `text/vnd.turbo-stream.html`.
   - Assert the response body contains a `<turbo-stream>` replace action targeting the todo row.
   - Run `bin/rails test test/controllers/todos_controller_test.rb` and then `bin/rails test`.

Things I should reject from the AI:
- A migration without `default: false, null: false`.
- Adding `high_priority` to the normal todo form/strong params.
- Using custom JavaScript, Stimulus, or `fetch()` for a feature Turbo can handle.
- Using `link_to ..., method: :patch` instead of `button_to`.
- A test that only checks success/redirect but does not prove the Turbo Stream MIME type.

### Part 4 Tests and Browser Verification

Automated tests:

- `bin/rails test test/controllers/todos_controller_test.rb`
  - 9 runs, 19 assertions, 0 failures, 0 errors, 0 skips
- `bin/rails test`
  - 13 runs, 27 assertions, 0 failures, 0 errors, 0 skips

Browser DevTools verification:

- Page tested: `http://localhost:3000/todos`
- Request URL: `http://localhost:3000/todos/1/toggle_priority`
- Status: `200 OK`
- Request `Accept` header included `text/vnd.turbo-stream.html`
- Response `Content-Type` was `text/vnd.turbo-stream.html; charset=utf-8`
- The page stayed on `/todos` and updated the todo without a full document reload.
- DevTools showed `POST` because Rails form method spoofing sends a normal form request, but the Rails route/action is still the intended `PATCH` toggle route.


## Pull Request

- Part 4 PR: https://github.com/NU-CS-Software-Studio-Spring-26/nu-cs-software-studio-spring-26-homework-5-hw5/pull/13
