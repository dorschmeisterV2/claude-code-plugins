# claude-code-plugins

Two small [Claude Code](https://claude.com/claude-code) plugins I built for my
own workflow. Both are about keeping a human in charge of pull requests when an
AI assistant is doing much of the typing. This is a personal project.

| Plugin | What it does |
|---|---|
| [`pr-review-workflow`](./pr-review-workflow) | Four skills that run a two-session PR review loop: one full-diff review with a strict bar for inline comments, triage before any fix, narrow verification of the fix diff, and a final docs pass. |
| [`comprehension-gate`](./comprehension-gate) | A `PreToolUse` hook that blocks `gh pr create` until the branch has passed (or explicitly skipped) a short Socratic interview about the change, run by the `/pr-gate` skill. |

## How the pieces fit

```mermaid
flowchart LR
    A[Session A: writes code] -->|gh pr create| G{comprehension-gate hook}
    G -->|no marker| Q[/pr-gate interview/]
    Q -->|pass or skip| G
    G -->|marker present| PR[PR opened]
    PR --> R[Session B: /review-pr]
    R -->|findings| T[Session A: /triage-pr-findings]
    T -->|fixes pushed| V[Session B: /verify-pr-fixes]
    V -->|clean| D[Session A: /reconcile-docs]
    V -->|new findings| T
```

- **Session A** is the coding session. **Session B** is a fresh session that
  did not write the code and only comments; it never edits or pushes.
- The gate stores a per-branch marker inside the repo's `.git/` directory, so
  nothing is committed and a branch is only gated once.

## Layout

```
.claude-plugin/marketplace.json      # marketplace manifest listing both plugins
pr-review-workflow/
  .claude-plugin/plugin.json
  skills/{review-pr,triage-pr-findings,verify-pr-fixes,reconcile-docs}/SKILL.md
comprehension-gate/
  .claude-plugin/plugin.json
  hooks/hooks.json                   # PreToolUse hook on the Bash tool
  scripts/gate-check.sh              # blocks `gh pr create` without a marker
  scripts/gate-mark.sh               # records pass / skip for the branch
  skills/pr-gate/SKILL.md            # the interview
```

## Install

```
claude plugin marketplace add dorschmeisterV2/claude-code-plugins
claude plugin install pr-review-workflow@noah-plugins
claude plugin install comprehension-gate@noah-plugins
```

`comprehension-gate` needs `jq` and `git`. Set `COMPREHENSION_GATE=off` to
disable the hook for a session.

## What I learned

- Writing skills as plain instructions: a skill cannot launch built-in slash
  commands, so each one has to carry its whole procedure.
- Hook mechanics: reading the tool call as JSON on stdin, matching a command
  safely with a regex, and using exit code 2 to block with a reason.
- Review process design: most review churn comes from re-reviewing unchanged
  code, so the loop pins a `Reviewed through <SHA>` checkpoint and later rounds
  look only at the diff since it.
- An opt-out that is cheap and recorded gets used honestly; a gate that cannot
  be skipped gets worked around.

## Credit

`comprehension-gate` adapts, with permission, the
[Senior Reviewer](https://www.aifirstengineering.org/learn/ai-first-engineering-tools/senior-reviewer)
by Professor Sebnem Onsay.
