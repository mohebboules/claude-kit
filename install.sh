#!/usr/bin/env bash
# Links claude-kit into ~/.claude. Safe to re-run.
set -euo pipefail

kit="$(cd "$(dirname "$0")" && pwd)"
claude="$HOME/.claude"
# Outside ~/.claude/skills, so a backed-up skill doesn't load twice.
backup="$claude/kit-backup-$(date +%Y-%m-%d-%H%M%S)"

link() {
  local target=$1 path=$2
  if [ -L "$path" ] && [ "$(readlink "$path")" = "$target" ]; then
    echo "ok       $path"
    return
  fi
  if [ -e "$path" ] || [ -L "$path" ]; then
    mkdir -p "$backup"
    mv "$path" "$backup/"
    echo "backup   $backup/$(basename "$path")"
  fi
  ln -s "$target" "$path"
  echo "linked   $path"
}

mkdir -p "$claude/skills"

link "$kit/global/CLAUDE.md" "$claude/CLAUDE.md"

for path in "$claude"/skills/*; do
  if [ -L "$path" ] && [[ "$(readlink "$path")" == "$kit/"* ]] && [ ! -e "$path" ]; then
    rm "$path"
    echo "removed  $path (renamed or deleted in the kit)"
  fi
done

for dir in "$kit"/skills/*/; do
  name="$(basename "$dir")"
  link "${dir%/}" "$claude/skills/$name"
done

cat <<EOF

Settings are not changed by this script.
Merge the permissions and attribution from:
  $kit/settings.snippet.json
into:
  $claude/settings.json
EOF
