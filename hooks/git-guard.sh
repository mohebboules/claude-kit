#!/usr/bin/env bash
# Small git guard for the few things permission rules can't express.
# Not a security boundary: GitHub branch protection is the real control for merges into main.
input=$(cat)
cmd=$(printf '%s' "$input" | jq -r '.tool_input.command // ""')
cwd=$(printf '%s' "$input" | jq -r '.cwd // "."')

deny() { echo "Blocked by git-guard: $1. Give Moheb the exact command instead." >&2; exit 2; }
has() { printf '%s' "$cmd" | grep -Eq -- "$1"; }

if has '(^|[;&|[:space:]])git[[:space:]]+push([[:space:]]|$)'; then
  branch=$(git -C "$cwd" rev-parse --abbrev-ref HEAD 2>/dev/null)
  case "$branch" in main|master) deny "current branch is $branch; push only feature branches" ;; esac
fi
has 'git[[:space:]]+reset[[:space:]](.*[[:space:]])?--hard' && deny "git reset --hard loses work"
has 'git[[:space:]]+clean[[:space:]]+-[a-zA-Z]*f' && deny "git clean -f deletes files"
has 'git[[:space:]]+branch[[:space:]](.*[[:space:]])?-D' && deny "no force branch delete"
has 'git[[:space:]].*--no-verify' && deny "don't skip git hooks"
exit 0
