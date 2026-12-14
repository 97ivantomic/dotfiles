# Agent instructions

## Responses

- Don't edit files in response to a question unless I explicitly ask.
- When listing options, number them and mark the one you'd pick.
- I often finish steps independently. Check the current state before telling
  me what's left. Skip completed steps and flag anything you can't verify.

## Code

### Style

- Name booleans as predicates: `isCameraShown`, not `showCamera`.
- Handle guard cases with early returns instead of nesting the main logic.
- Brace `if` bodies and put `return` on its own line.
- Put private functions below public ones.
- Wrap Markdown at 120 characters, except for URLs, tables and code blocks.

### Comments and messages

- Use comments to explain intent and constraints. Don't restate the code.
- Limit comments, names and messages to what the module itself knows.
- Describe the condition without assuming its cause: "sending may already have
  finished", not "the send task may already have run".
- Describe what the module does, not who uses it or why: "fails while a watch
  process is running", not "refuses to deploy while the dev server is running".

## Making changes

- Don't run builds in dev — a watch process is usually running.
- Don't run lint or formatters if a pre-commit hook already runs them.
- When changing localized copy, update it in every supported language.
- Don't refactor or reformat code the change doesn't need.
- If a change would be awkward, first propose a separate refactoring commit
  to simplify it.

## Tests

- Reproduce bugs with a failing test before fixing them.
- Order tests by execution path: simplest failure first, happy path last.
- Name tests by intent, not the specific input: "rejects a code that is too
  short", not "rejects a 5-letter code".
- Assert only what the test name promises. Split unrelated assertions
  into separate tests.

## Git

- Prefer short branch names.
- Only commit after I approve the commit message.
- Scope git commands that print file contents to relevant paths. Git can
  expose committed files hidden by the sandbox.
- Before rewriting history, verify the current branch and recent commits.
  Stop if either is unexpected.
- Use full commit hashes and branch names when rewriting history. Never use `HEAD~n`.
