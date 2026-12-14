#!/usr/bin/env bash
# Blocks merges, risky pushes and destructive local git commands.
. "$(dirname "$(readlink -f "$0")")/lib.sh"

seg_matches '^gh pr merge(\s|$)' && block "only Moheb merges PRs"
seg_matches '^gh api .*pulls/[0-9]+/merge' && block "only Moheb merges PRs"
seg_matches '^git merge(\s|$)' && block "only Moheb merges"

if seg_matches '^git push(\s|$)'; then
  seg_matches '^git push.*(\s-f(\s|$)|\s--force|\s\+[^[:space:]]+|\s--mirror|\s--delete|\s-d(\s|$)|\s:[^[:space:]]+)' \
    && block "no force push, mirror or remote delete"
  seg_matches '^git push.*[[:space:]:/](main|master)(\s|$)' && block "no pushing to main/master"
  # If the push may run in another directory (cd, -C, --git-dir), we can't know its branch.
  printf '%s' "$CMD" | grep -Eq -- '(^|[;&|[:space:]({])(cd|pushd|popd)([[:space:]]|$)|GIT_DIR=|GIT_WORK_TREE=|env[[:space:]].*(-C|--chdir)|git[[:space:]].*(-C|--git-dir|--work-tree)[[:space:]=]' \
    && block "push runs in another directory; run it from the repo itself"
  branch=$(git -C "${CWD:-.}" rev-parse --abbrev-ref HEAD 2>/dev/null || true)
  case "$branch" in
    main|master) block "current branch is $branch; push only feature branches" ;;
  esac
fi

seg_matches '^git (commit|push|merge|rebase)(\s.*)?\s--no-verify' && block "don't skip git hooks"
seg_matches '^git reset(\s.*)?\s--hard' && block "git reset --hard loses work"
seg_matches '^git clean(\s.*)?\s-[a-zA-Z]*f' && block "git clean -f deletes files"
seg_matches '^git branch(\s.*)?\s(-D|--delete\s+--force|--force\s+--delete)' && block "no force branch delete"
seg_matches '^git (checkout|restore)(\s+--)?(\s+\S+)*\s+\.$' && block "this discards all local changes"
seg_matches '^git (filter-branch|filter-repo|update-ref)(\s|$)' && block "history rewrite"

exit 0
