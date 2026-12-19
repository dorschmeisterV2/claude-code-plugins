---
name: triage-pr-findings
description: "Use when the user says '/triage-pr-findings' or asks to triage/address a PR review. This is the coding-session (Session A) step after a '/review-pr' or '/verify-pr-fixes' round: triage every finding (Accept / Reject with evidence / Defer / Decision needed) before editing, fix only accepted defects with the smallest in-scope change, self-review exactly the fix diff, then reply to each thread with its disposition. Always trigger on '/triage-pr-findings'."
---

# /triage-pr-findings — Triage and fix review findings (coding session)

## Usage

```
/triage-pr-findings
```

Operates on the latest review round of the current branch's PR. **Check both
surfaces** — formal reviews (`gh pr view --json reviews`, `gh api .../pulls/N/comments`)
and PR conversation comments (`gh api .../issues/N/comments`) — and take
whichever round is newest; the reviewer may use either.

> **Repo-local variants win.** If this repo carries its own copy of this skill
> in `.claude/skills/`, use that copy instead of this one.

## Workflow

### 1. Triage before editing — no exceptions

Classify every finding first and show the user the full table before touching
any file:

| Disposition | Meaning |
|---|---|
| **Accept** | Demonstrated in-scope defect; will fix this round. |
| **Reject** | Not a real defect — state the concrete evidence (code path, test, spec line, resource definition, provider docs) that refutes it. |
| **Defer** | Real but out of this PR's declared scope; name where it goes (the repo's tracking docs, a tracker issue, a follow-up PR). |
| **Decision needed** | Requires an operator (user) decision; do not resolve it yourself. |

The user is the operator: they confirm the table (especially any Reject and
every Decision-needed item) before fixes start.

### 2. Fix only accepted defects

- Prefer the **smallest in-scope fix**. Do not add a shared helper, an
  architecture guard, a public contract, a new module, or an out-of-scope
  change without an explicit operator decision.
- If behavior changes, keep the normative spec / decision record / runbook
  current in the same commit — anything a consumer or operator relies on to be
  correct *now*. **Defer** derived docs — changelog-style entries, status
  tables, TODO/COMPLETED reconciliation — to `/reconcile-docs` after the code
  settles.
- Default to **one fix-up commit per review round** (split only when findings
  need independent revert-ability).
- The user runs any commands that touch real environments (`terraform
  validate`/`plan`, deploys) and reports the output; this session does not run
  them.

### 3. Gate the fix diff

Before handing off, self-review **exactly the fix diff**
(`git diff <checkpoint>..HEAD`) — do not try to run `/code-review`; built-in
review commands can only be launched by the user typing them, not from a
skill. Re-read each hunk in its surrounding context and check it against the
same inline-comment bar the reviewer uses (a fix can introduce the very defect
class it repairs). Fix only demonstrated defects this pass surfaces; no new
scope.

### 4. Hand off the push, then reply to threads

The user pushes (this session does not `git push` unprompted). After the push,
reply to **each** finding's thread with its disposition and, for fixes, the
commit SHA and a one-line verification (what now proves it correct). Remind
the user to hand the reviewer the prior checkpoint SHA and the new head for
`/verify-pr-fixes`.
