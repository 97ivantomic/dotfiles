---
name: commit
description: Propose commit messages and make commits. Use whenever about to commit, write or reword a commit message, or split changes into commits.
---

# Commit

## Workflow

- Don't commit until I approve a message. Propose one subject, or several when
  there are genuinely different ways to word it. Give each one a different
  angle (the behavior it adds, the problem it fixes, the mechanism) instead of
  rewording the same idea. If several scopes fit, list them too.
- Keep each commit to one logical change; propose splitting unrelated changes.
- Stage only files you changed; never commit -a.
## Subject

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

## Body

- Add a body only when the why isn't obvious from the subject and diff (a
  workaround, a rejected alternative, a bug cause the diff doesn't show, an
  external constraint). One or two sentences.
