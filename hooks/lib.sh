#!/usr/bin/env bash
# Shared helpers for the guard hooks. Each guard sources this file.
# Input: the PreToolUse JSON on stdin. Block = exit 2 with the reason on stderr.

set -u

if ! command -v jq >/dev/null 2>&1; then
  echo "guard: jq not found, blocking to stay safe" >&2
  exit 2
fi

INPUT=$(cat)
CMD=$(printf '%s' "$INPUT" | jq -r '.tool_input.command // ""')
CWD=$(printf '%s' "$INPUT" | jq -r '.cwd // ""')

block() {
  echo "Blocked by $(basename "$0" .sh): $1. Give Moheb the exact command instead." >&2
  exit 2
}

# One simple command per line, normalized so prefixes can't hide the real tool:
# split on && || ; | & $( ` ( ) and newlines, then strip VAR=value, sudo, command, exec,
# npx/bunx/pnpm dlx/pnpm exec/yarn dlx, and git global options (-C, -c, --x=y, --no-pager).
SEGMENTS=$(printf '%s' "$CMD" | jq -Rrs '
  def strip(re; rep): until(. == sub(re; rep); sub(re; rep));
  [splits("&&|\\|\\||;|\\||&|\\$\\(|`|\\(|\\)|\\n")]
  | .[]
  | gsub("^\\s+|\\s+$"; "")
  | strip("^([\"'\''\\\\{]+|[A-Za-z_][A-Za-z0-9_]*=\\S*\\s+|(sudo|command|exec|nohup|time|builtin)\\s+|env(\\s+-\\S+)*\\s+|nice(\\s+-n\\s*\\S+|\\s+-\\d+)?\\s+|xargs(\\s+-\\S+)*\\s+|(bash|sh|zsh|dash)\\s+(-\\S+\\s+)*-c\\s+|eval\\s+|npx(\\s+(-y|--yes))?\\s+|bunx\\s+|pnpm\\s+(dlx|exec)\\s+|yarn\\s+dlx\\s+|/\\S*/)"; "")
  | gsub("[\"'\''}]+$"; "")
  | strip("^git\\s+(-C\\s+\\S+|-c\\s+\\S+|--[a-z-]+=\\S+|--no-pager|-P)\\s+"; "git ")
  | select(length > 0)')

# seg_matches REGEX: true if any normalized command matches (extended regex, case-sensitive).
seg_matches() {
  printf '%s\n' "$SEGMENTS" | grep -Eq -- "$1"
}
