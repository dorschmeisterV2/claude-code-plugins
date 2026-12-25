# comprehension-gate

A gate between "the branch is ready" and "the PR is open". Before Claude runs
`gh pr create`, the user has to have either passed a short Socratic interview
about the change (`/pr-gate`) or explicitly skipped it. The interview format
is adapted from the [Senior Reviewer](https://www.aifirstengineering.org/learn/ai-first-engineering-tools/senior-reviewer)
by Professor Sebnem Onsay, which I first used in CSE 331 at Michigan State: one question at a time, no answers revealed before an
attempt, honest partial grading, and a ladder of smaller questions when the
user is stuck.

I built it for myself: when Claude writes most of a change, I still want to
be able to explain it before my name goes on the PR.

## Pieces

| Path | What |
|---|---|
| `skills/pr-gate/SKILL.md` | The interview: roles, artifacts, hard rules, question plan, verdict, opt-out. |
| `hooks/hooks.json` | PreToolUse hook on the Bash tool. |
| `scripts/gate-check.sh` | The hook body. Exits 0 for anything that is not `gh pr create`; otherwise blocks unless the current branch has a marker. |
| `scripts/gate-mark.sh` | `pass` or `skip` with a reason. Writes `<git-dir>/comprehension-gate/<branch>.{pass,skip}` with timestamp and HEAD SHA. Never committed. |

## Opt-out

Any of these lets the PR open without the interview:

- Tell Claude to skip ("skip the gate", "not needed"); it records the skip
  and moves on. One sentence of pushback at most.
- `/pr-gate skip <reason>`.
- `COMPREHENSION_GATE=off` in the environment disables the hook entirely
  (for a whole session or container).

The marker is per branch, so a branch is gated once. Delete the marker file
to re-gate.

## Install

```
claude plugin marketplace add dorschmeisterV2/claude-code-plugins
claude plugin install comprehension-gate@noah-plugins
```

The hook needs `jq` and `git` on the PATH. Installs are recorded per Claude
config directory, so with several devcontainers set `CLAUDE_CONFIG_DIR` (or
run the commands inside each container). After editing the plugin,
`claude plugin update comprehension-gate` refreshes the installed copy.

## Credit

The interview format is adapted, with permission, from the
[Senior Reviewer](https://www.aifirstengineering.org/learn/ai-first-engineering-tools/senior-reviewer)
by Professor Sebnem Onsay (AI First Engineering). The original is a course
tool; this plugin reworks its rules for reviewing real code changes before a
pull request.
