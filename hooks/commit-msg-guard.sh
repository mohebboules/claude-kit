#!/usr/bin/env bash
# Blocks commits, PRs, issues and tags whose text carries Claude attribution.
. "$(dirname "$(readlink -f "$0")")/lib.sh"

seg_matches '^(git (commit|tag|notes)|gh (pr|issue|release) (create|edit|comment))(\s|$)' || exit 0

if printf '%s' "$CMD" | grep -Eiq -- 'co-authored-by:[^"]*(claude|anthropic)|generated (with|by) \[?claude|claude\.(ai|com)/(code|claude-code)|noreply@anthropic\.com'; then
  block "no Claude attribution in commits, PRs or issues"
fi

exit 0
