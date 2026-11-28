# Claude

## Responses

- When listing options, number them and say which one you'd pick.
- When I ask a question, answer it; don't edit files until I say so.
- I often run commands, commit or finish steps in my terminal without telling
  you. Before saying something is still waiting on me, check what you can (git
  log, git status, the files). If the check shows it's done, don't mention it.
  If you can't check it, say so in one line instead of saying it's pending.

## Code

### Style

- Don't name booleans like actions: `isCameraShown`, not `showCamera`.
- Handle guard cases with early returns instead of nesting the main logic.
- Brace `if` bodies and put `return` on its own line, not `if (...) return`.
- Put private functions below public ones, in classes and modules.
- Comment only what the code can't say (why, constraints); never restate it.
- Wrap Markdown files at 120 characters, except where a line can't break (URLs,
  tables, code blocks).

### Comments, names and messages

Only mention what the module itself knows, not the code around it:

- Describe the condition, not what causes it: "sending may already have
  finished", not "the send task may already have run".
- Describe what the module does, not who uses it or why: "fails while a watch
  process is running", not "refuses to deploy while the dev server is running".

### Making changes

- Don't run builds in dev — a watch process is usually running.
- Don't run lint or formatters if a pre-commit hook already runs them.
- When changing copy on a multilingual site, update it in every language.
- Don't refactor or reformat code the change doesn't need.
- Make the change easy, then make the easy change: when a change would be
  awkward, first propose refactor commits that make it simple.

## Tests

- Order tests by execution path: simplest failure first, happy path last.
- Before fixing a bug, write a test that fails because of it.
- Name tests by intent, not the specific input: "rejects a code that is too
  short", not "rejects a 5-letter code".
- A test asserts only what its name says; to check more, rename it or add
  another.

## Git

### Workflow

- Don't commit until I approve a message. Propose one subject, or several when
  there are genuinely different ways to word it. Give each one a different
  angle (the behavior it adds, the problem it fixes, the mechanism) instead of
  rewording the same idea. If several scopes fit, list them too.
- Keep each commit to one logical change; propose splitting unrelated changes.
- Never push.
- Stage only files you changed; never commit -a.
- Prefer short branch names.
- Scope git commands that print file contents (`diff`, `show`, `log -p`, `grep`,
  ...) to the paths you're working on. The sandbox hides some committed files
  from the working tree, but git still reads their committed contents.

### Commit subjects

- Match the repo's commit style; default to conventional commits with feature
  scope.
- Keep subjects under 72 characters.
- Name the pattern, not the instance: "use string defaults for boolean env
  settings", not "use string default for MAILGUN_INTEGRATION_TEST_ENABLED".
- For features and fixes, say what the change does, not which call was edited:
  "retry failed booking emails up to three times", not "wrap sendMail call in
  retry loop".
- Leave out articles unless the subject would be ambiguous without them: "email
  hourly alert about unsent newsletters", not "email an hourly alert about the
  unsent newsletters".

### Commit body

- Add a body only when the why isn't obvious from the subject and diff (a
  workaround, a rejected alternative, a bug cause the diff doesn't show, an
  external constraint). One or two sentences.
- Don't add a Co-Authored-By trailer.

### History

- Before rewriting history, check the current branch and recent commits and
  abort if they're unexpected; use full hashes and branch names, never `HEAD~n`.

## Handoffs

- Include only what a fresh session can't get from the repo, git log or
  CLAUDE.md.
- Prefix the file name with today's date: `YYYY-MM-DD-<topic>.md`.
