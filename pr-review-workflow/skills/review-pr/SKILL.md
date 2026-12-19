---
name: review-pr
description: "Use when the user says '/review-pr' or asks for the full-diff review of a PR. This is the reviewing-session (Session B) entry point: it reviews the whole branch diff itself (file by file, with adversarial verification of every candidate finding), posts inline comments only for demonstrated defects with a concrete failure path, puts everything else in one NONBLOCKING summary, and ends with a 'Reviewed through <SHA>' checkpoint. Always trigger on '/review-pr'."
---

# /review-pr — Full-diff PR review (reviewing session)

## Usage

```
/review-pr [PR number or URL]
```

Without an argument, review the PR for the current branch (`gh pr view`). If no
open PR exists, say so and stop.

This session is the **reviewer**. It must be a fresh session that did not write
the code. Comments only: no `Edit`, no `Write`, no commits, no pushes. Findings
land as PR comments and nowhere else. Do not run commands that touch real
environments (`terraform plan`/`apply`, deploys, database migrations) — reason
from the code and any CI or plan output attached to the PR.

> **Repo-local variants win.** If the repo under review carries its own copy of
> this skill in `.claude/skills/` (a version sharpened for its stack), use that
> copy instead of this one.

## Workflow

1. **Read the repo's CLAUDE.md / convention docs first** — they define the
   stack, the contracts, and the scope norms this review is judged against.
2. **Check out the PR head.** `gh pr checkout <n>` (or fetch the head branch),
   record the head SHA. Read the PR description — it declares the scope this
   review is judged against.
3. **Review the whole branch diff yourself.** Do not try to run `/code-review`
   or any other built-in review command — those can only be launched by the
   user typing them, not from a skill. The procedure:
   - Compute the full diff: `gh pr diff <n>`, or
     `git diff $(git merge-base origin/<base> HEAD)..HEAD` against the PR's
     base branch.
   - Walk it **file by file**. For each changed file, read enough surrounding
     code to judge the change in context — callers of changed functions, the
     rest of the module, resources and outputs the change references. Never
     judge a hunk in isolation.
   - Collect **candidate findings** in the five bar categories below as you
     go; don't post anything yet.
   - **Adversarially verify every candidate before posting:** assume the
     author is right and try to refute your own finding by re-reading the
     relevant code. Post it inline only if you can still write its concrete
     failure path afterwards; otherwise demote it to the NONBLOCKING summary
     or drop it.

   This is the **only** full-diff review this PR gets. Later rounds go through
   `/verify-pr-fixes` and look at the fix diff only — never re-review the whole
   branch again.
4. **Post findings under the inline-comment bar below.**
5. **End the review — and your final chat message — with:**
   `Reviewed through <head SHA>` (full SHA). This checkpoint is the input to
   `/verify-pr-fixes`, so it must be present and exact.

## The inline-comment bar

An inline comment is allowed **only** for a demonstrated defect, in the PR's
declared scope, in one of these categories — adapt the concrete meaning to the
repo's stack:

- **Correctness** — wrong behavior on a reachable input or state. For
  infrastructure code: a resource or expression that will fail to provision or
  provisions something other than what the PR declares (wrong references,
  count/for_each errors, invalid arguments).
- **Security** — authn/authz bypass, injection, PII (personally identifiable
  information) leaking into logs or responses, over-broad security-group rules
  or IAM (Identity and Access Management) policies, unintended public
  exposure — and any secret/credential committed in code or state, which is
  always blocking, no exceptions.
- **Data / state safety** — data loss or corruption, broken transactional
  guarantees, a schema migration that is destructive, non-rerunnable, or
  diverges from the model; for infrastructure: a change that would destroy or
  replace stateful resources on apply, or moves/renames resources without
  state-migration handling.
- **Rollout safety** — apply/deploy-order dependencies, one-time operator
  bootstrap steps that aren't documented, or a change that can't be rolled out
  cleanly from the currently deployed state.
- **Contract** — a breaking change to a surface something else consumes: API
  routes, DTO shapes, status codes, auth requirements; a module's variables,
  outputs, or remote-state shapes; a library's public API.

Every inline comment must include a **concrete failure path**: the specific
input, state, or apply scenario and the wrong outcome that follows. If you
cannot write that sentence, the finding does not clear the bar — it goes in the
summary instead.

## Everything else is NONBLOCKING

Cleanup, speculative future misuse, optional abstractions, style, naming,
formatting, test-coverage wishes, and doc polish go in **one** PR summary
comment, clearly labeled **NONBLOCKING**, never as inline comments. Do not flag
code comments or docs wording unless a doc states a contract the code
demonstrably violates. This split exists to stop multi-round review churn —
respect it.
