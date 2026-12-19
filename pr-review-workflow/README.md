# pr-review-workflow

Portable Claude Code plugin carrying a two-session PR (pull request) review
loop, so the four skills are available in every repo without committing
`.claude/skills/` to each one. The loop is modeled on how a senior engineer I
work with reviews: one full review, then narrow verification rounds, so a PR
does not churn through repeated full re-reviews.

## The loop

| Skill | Session | What it does |
|---|---|---|
| `/review-pr` | B (reviewer) | The **only** full-diff review a PR gets. Inline comment = demonstrated defect with a concrete failure path; everything else in one NONBLOCKING summary. Ends `Reviewed through <SHA>`. |
| `/triage-pr-findings` | A (coder) | Accept / Reject-with-evidence / Defer / Decision-needed table **before** editing; smallest in-scope fix; self-review of exactly the fix diff. |
| `/verify-pr-fixes` | B (reviewer) | Verifies each named finding, then inspects **only** the checkpoint→head diff. Never re-reviews unchanged code. |
| `/reconcile-docs` | A (coder) | One docs-only commit reconciling derived docs to final behavior, stripping review-round chronology. |

Session B is always a fresh session that did not write the code: comments
only, no edits, no pushes. The user is the merge gatekeeper.

## Relationship to repo-local skills

A repo can carry its own copies of these skills in `.claude/skills/`,
sharpened for its stack (for example a .NET service lens or a Terraform
lens). Plugin skills are namespaced (`pr-review-workflow:review-pr`), so they
never collide with, shadow, or modify a repo's own skills, and each plugin
skill starts by deferring to a repo-local variant when one exists. This
plugin is the generic version for every other repo.

## Install

```
claude plugin marketplace add dorschmeisterV2/claude-code-plugins
claude plugin install pr-review-workflow@noah-plugins
```

Plugin installs are recorded per Claude config directory. If you run Claude
Code in several devcontainers, each with its own `CLAUDE_CONFIG_DIR`, run the
two commands once inside each one.
