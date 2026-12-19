#!/bin/bash
# Mark the current branch as having passed or skipped the comprehension gate.
#   gate-mark.sh pass "one-line summary"
#   gate-mark.sh skip "reason"
# Markers live in the repo's git dir (never committed):
#   <git-dir>/comprehension-gate/<branch>.pass | .skip
set -euo pipefail

verdict="${1:-}"
reason="${2:-}"
case "$verdict" in
  pass|skip) ;;
  *) echo "usage: gate-mark.sh pass|skip [reason]" >&2; exit 1 ;;
esac

git_dir="$(git rev-parse --git-dir 2>/dev/null)" || { echo "not in a git repo" >&2; exit 1; }
branch="$(git rev-parse --abbrev-ref HEAD 2>/dev/null)"
[ -n "$branch" ] && [ "$branch" != "HEAD" ] || { echo "detached HEAD: check out a branch first" >&2; exit 1; }
sha="$(git rev-parse --short HEAD)"

dir="$git_dir/comprehension-gate"
mkdir -p "$dir"
safe="$(printf '%s' "$branch" | tr '/' '__')"
# a new verdict replaces the other kind, so a branch has exactly one marker
rm -f "$dir/$safe.pass" "$dir/$safe.skip"
printf 'verdict=%s\nbranch=%s\nhead=%s\nwhen=%s\nreason=%s\n' \
  "$verdict" "$branch" "$sha" "$(date '+%Y-%m-%d %H:%M %Z')" "$reason" > "$dir/$safe.$verdict"
echo "comprehension gate: $verdict recorded for '$branch' at $sha"
