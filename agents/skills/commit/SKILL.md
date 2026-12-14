---
name: commit
description: Use when proposing, writing or rewording commit messages, committing changes, or splitting commits.
---

# Commit

## Workflow

- Propose one subject by default. Offer alternatives only when they
  emphasize different aspects of the change. List other scopes when several fit.
- Keep each commit to one logical change. Suggest splitting unrelated changes.

## Subject

- Match the repo's commit style. Default to conventional commits with feature scope.
- Keep subjects under 72 characters.
- Name the pattern, not the instance: "use string defaults for boolean env
  settings", not "use string default for MAILGUN_INTEGRATION_TEST_ENABLED".
- Describe behavior, not implementation: "retry failed booking emails up
  to three times", not "wrap sendMail call in retry loop".
- Omit articles unless needed for clarity.

## Body

- Add a body only when the subject and diff don't explain why.
  Keep it to one or two sentences.
