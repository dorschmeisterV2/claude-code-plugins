#!/bin/bash
# PreToolUse hook (Bash tool). Blocks `gh pr create` on a branch that has no
# comprehension-gate marker. Everything else passes through untouched.
# Exit 0 = allow. Exit 2 = block; stderr is shown to Claude as the reason.
set -uo pipefail

[ "${COMPREHENSION_GATE:-on}" = "off" ] && exit 0

input="$(cat)"
cmd="$(printf '%s' "$input" | jq -r '.tool_input.command // empty' 2>/dev/null)"
[ -n "$cmd" ] || exit 0

# Only PR creation is gated. Match `gh pr create` anywhere in the command,
# including after `&&` or `;`, but not `gh pr view` / `edit` / `comment`.
printf '%s' "$cmd" | grep -Eq '(^|[;&|[:space:]])gh[[:space:]]+pr[[:space:]]+create([[:space:]]|$)' || exit 0

cwd="$(printf '%s' "$input" | jq -r '.cwd // empty' 2>/dev/null)"
[ -n "$cwd" ] && cd "$cwd" 2>/dev/null

git_dir="$(git rev-parse --git-dir 2>/dev/null)" || exit 0   # not a repo: nothing to gate
branch="$(git rev-parse --abbrev-ref HEAD 2>/dev/null)"
[ -n "$branch" ] && [ "$branch" != "HEAD" ] || exit 0
safe="$(printf '%s' "$branch" | tr '/' '__')"
dir="$git_dir/comprehension-gate"

if [ -f "$dir/$safe.pass" ] || [ -f "$dir/$safe.skip" ]; then
  exit 0
fi

cat >&2 <<EOF
Comprehension gate: branch '$branch' has no pass or skip marker, so 'gh pr create' is blocked.
Run the /pr-gate skill (comprehension-gate:pr-gate) with the user first. If the user opts out, record it:
  ${CLAUDE_PLUGIN_ROOT:-<plugin root>}/scripts/gate-mark.sh skip "<their reason>"
then rerun the command. COMPREHENSION_GATE=off disables this hook for the session.
EOF
exit 2
