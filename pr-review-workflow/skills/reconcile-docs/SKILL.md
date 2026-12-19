---
name: reconcile-docs
description: "Use when the user says '/reconcile-docs' or says the code is settled and asks to reconcile derived docs. Coding-session (Session A) final step after review rounds are clean: one documentation-only diff that updates derived docs to the net final behavior and strips review-round chronology. Always trigger on '/reconcile-docs'."
---

# /reconcile-docs — One-time derived-docs reconciliation (coding session)

## Usage

```
/reconcile-docs [settled head SHA]
```

Run once per PR, after the verification round is clean and the code is
settled. This produces a **documentation-only diff** — no code or
infrastructure changes may ride along.

> **Repo-local variants win.** If this repo carries its own copy of this skill
> in `.claude/skills/`, use that copy instead of this one.

## Workflow

1. **Reconcile derived docs to the net final behavior.** Which docs are
   "derived" is the repo's call — check its CLAUDE.md and docs layout. Typical
   candidates:
   - Tracking docs (`TODO.md` / `COMPLETED.md`, spec status tables) — move
     finished items, update follow-ups, including anything Deferred during
     triage that was pointed here (make sure it actually landed).
   - Decision records — records already updated during fixes stay; make sure
     none still describes a superseded design.
   - READMEs and runbooks touched by the change — inputs, outputs, bootstrap
     or apply steps, rollout ordering, anything a consumer or operator reads.
2. **Remove review-round chronology.** Docs describe the final state, not the
   journey: no "changed in review", no superseded designs kept for context,
   no reviewer-directed rationale ("per review feedback…"). If a decision
   record's *reasoning* changed during review, state the final reasoning
   plainly.
3. **Commit the docs-only diff** with the round's issue tag (via the repo's
   `/commit` skill if it has one, otherwise a plain commit); the user pushes
   or authorizes the push.
