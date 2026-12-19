---
name: verify-pr-fixes
description: "Use when the user says '/verify-pr-fixes' or says PR fixes are pushed and asks for the verification round. Reviewing-session (Session B) skill: verifies each named finding from the previous round, then inspects exactly the checkpoint-to-head diff for fix-induced regressions. Never re-reviews unchanged code. Ends with a new 'Reviewed through <SHA>' checkpoint. Always trigger on '/verify-pr-fixes'."
---

# /verify-pr-fixes — Verification round (reviewing session)

## Usage

```
/verify-pr-fixes <checkpoint SHA> [new head SHA]
```

The checkpoint SHA is the one from the previous round's `Reviewed through
<SHA>` line (find it in the PR comments if not supplied). The new head
defaults to the PR branch's current head. If there is no prior checkpoint,
stop — the PR needs `/review-pr` first, not this skill.

Same session rules as `/review-pr`: fresh session, comments only, no edits,
no pushes, no commands that touch real environments.

> **Repo-local variants win.** If this repo carries its own copy of this skill
> in `.claude/skills/`, use that copy instead of this one.

## Workflow

1. **Fetch the branch** and resolve both SHAs.
2. **Verify each named finding** from the previous round against its thread's
   stated disposition: Accepted findings must be demonstrably fixed; Rejected
   findings' evidence must hold; Deferred findings must actually be recorded
   where the thread says they went. Resolve or reply on each thread
   accordingly.
3. **Inspect exactly `git diff <checkpoint>..<head>`** for fix-induced
   regressions. Do **not** review unchanged code, and do not raise a new
   finding on it unless this exact diff invalidates it (e.g. a fix changed a
   caller's assumptions, or broke a reference or output something else
   depends on).
4. **Only demonstrated blocking regressions get inline comments** — same bar
   and categories as `/review-pr`, concrete failure path required. Keep
   nonblocking observations in the PR summary comment, clearly labeled
   NONBLOCKING.
5. **End the review — and your final chat message — with:**
   `Reviewed through <new head SHA>`. If everything verified clean, say so
   explicitly; that is the user's signal the PR is ready for the merge
   decision (the user is the merge gatekeeper — never approve-and-merge on
   agent consensus).
