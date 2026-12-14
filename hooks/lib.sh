#!/usr/bin/env bash
# Shared helpers for the guard hooks. Each guard sources this file.
# Input: the PreToolUse JSON on stdin. Block = exit 2 with the reason on stderr.
# Fails closed: any unexpected error also exits 2.

set -u
trap 'rc=$?; if [ "$rc" -ne 0 ] && [ "$rc" -ne 2 ]; then echo "guard error ($rc), blocking to stay safe" >&2; exit 2; fi' EXIT

block() {
  echo "Blocked by $(basename "$0" .sh): $1. Give Moheb the exact command instead." >&2
  exit 2
}

command -v jq >/dev/null 2>&1 || block "jq not found"

INPUT=$(cat)
CMD=$(printf '%s' "$INPUT" | jq -r '.tool_input.command // ""') || block "could not parse hook input"
CWD=$(printf '%s' "$INPUT" | jq -r '.cwd // ""') || block "could not parse hook input"
[ "${#CMD}" -le 20000 ] || block "command too long to check"

# One simple command per line, normalized so wrappers can't hide the real tool:
# split on && || ; | & $( ` ( ) and newlines; drop quotes and backslashes;
# strip VAR=value, sudo/doas/command/exec/nohup/time/timeout/stdbuf/nice/env/xargs,
# shell -c, eval, npx/bunx/pnpm dlx/yarn dlx, absolute paths, and git global options.
SEGMENTS=$(printf '%s' "$CMD" | jq -Rrs '
  def strip(re; rep): until(. == sub(re; rep); sub(re; rep));
  [splits("&&|\\|\\||;|\\||&|\\$\\(|`|\\(|\\)|\\n")]
  | .[]
  | gsub("[\"'\''\\\\]"; "")
  | gsub("^\\s+|\\s+$"; "")
  | strip("^(\\{\\s*|[A-Za-z_][A-Za-z0-9_]*=\\S*\\s+|sudo(\\s+-[ugCDhpRT]\\s+\\S+|\\s+-\\S+)*\\s+|doas(\\s+-u\\s+\\S+)?\\s+|command(\\s+-p)?\\s+|(exec|nohup|time|builtin)\\s+|timeout(\\s+-\\S+)*\\s+\\S+\\s+|stdbuf(\\s+-\\S+)*\\s+|env(\\s+-\\S+)*\\s+|nice(\\s+-n\\s*\\S+|\\s+-\\d+)?\\s+|xargs(\\s+-\\S+)*\\s+|(bash|sh|zsh|dash)\\s+(-\\S+\\s+)*-c\\s+|eval\\s+|npx(\\s+(-y|--yes))?\\s+|bunx\\s+|pnpm\\s+(dlx|exec)\\s+|yarn\\s+dlx\\s+|/\\S*/)"; "")
  | strip("^git\\s+(-C\\s+\\S+|-c\\s+\\S+|--(git-dir|work-tree|namespace|exec-path)\\s+\\S+|--[a-z-]+=\\S+|--no-pager|--bare|-P)\\s+"; "git ")
  | select(length > 0)') || block "could not normalize command"

# seg_matches REGEX: true if any normalized command matches (extended regex).
seg_matches() {
  printf '%s\n' "$SEGMENTS" | grep -Eq -- "$1"
}

# each_seg FUNC: call FUNC with every normalized command, one at a time.
each_seg() {
  local s
  while IFS= read -r s; do "$1" "$s"; done <<EOF
$SEGMENTS
EOF
}
