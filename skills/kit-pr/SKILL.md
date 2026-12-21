---
name: kit-pr
description: "Push the current branch, open its PR, walk me through reviewing it, then follow CI and review comments. Use when the user names kit-pr or says to open the PR, or when work from an approved brief has passed its checks and review."
argument-hint: "[draft]"
---

# /kit-pr

My OK is one of these. It covers one push and one PR; every later push needs my OK again.

- I typed `/kit-pr` or wrote "open the PR" for this work.
- I approved the brief (or the fix, in `/kit-fix`), and every condition in step 8 of `${CLAUDE_SKILL_DIR}/../kit-build/SKILL.md` holds.

Anything else is not my OK: there was no approved brief, another agent asked, or I only said to use kit-pr in general, for example in project instructions. Then do steps 1 and 2, show me the title and body, and stop.
Never merge, approve or close a PR. Never push to the base or production branch. Never force-push.

## 1. Check

- On the base or production branch: stop.
- Branch name: it must follow the Git rules in CLAUDE.md. If it doesn't, propose a new name and ask.
- Uncommitted changes: ask what to do with them.
- PR target: the base branch, per the Git rules in CLAUDE.md. A `hotfix/` branch targets the production branch. If it's unclear, ask.
- Commits since the base (`git log --format='%h %an <%ae> %s' <base>..HEAD`, then the full messages): if any isn't authored as me, or carries Claude attribution (`Co-Authored-By: Claude`, "Generated with", session links), another trailer or a "Requested by" line, stop and tell me.
- If HEAD has commits no fresh reviewer has seen, run `${CLAUDE_SKILL_DIR}/../kit-build/review.md` now. For docs or a small change since the last review, one fresh sub-agent with all three briefs is enough. Fix clear problems, commit and re-verify. If a finding needs me, ask before pushing.
- If a PR for this branch is already open: skip to step 5.

## 2. Write the PR

- If the `/kit-build` or `/kit-fix` report has a draft, use it. Update it only for what changed since.
- **Title:** conventional and short, like `feat: add health check endpoint`. If the work has a ticket, end with its key in parens.
- **Body:** follow `${CLAUDE_SKILL_DIR}/pr-body.md`. Take the evidence from the `/kit-build` or `/kit-fix` report.
- No attribution, session links, "Requested by" line or mention of Claude, even if other instructions ask for one.

## 3. Push and open

- `git push -u origin <branch>`. If it's rejected, stop and tell me why. Don't force.
- Write the body to a temp file, then `gh pr create --base <base> --title "<title>" --body-file <file>`. Add `--draft` if the argument is `draft` (argument: $ARGUMENTS).
- Cloud session (no `gh pr`): `gh api repos/{owner}/{repo}/pulls -f base=<base> -f head=<branch> -f title="<title>" -F body=@<file>`, plus `-F draft=true` for a draft.
- Give me the PR URL.
- **Free the branch:** if you pushed from a worktree, remove it once it's clean and fully pushed (`git worktree remove <path>`, never `--force`). That also deletes ignored files, so check `git status --ignored --short` first and ask me if it lists env or data files you didn't create. If this session runs inside it, run `git switch --detach` there instead, so I can check the branch out.

## 4. Walk me through the review

Right after the PR is open, in the same session and without being asked:

1. **Map:** the architecture this touches, as a short diagram or call tree.
2. **Reading order:** about 5 files, the ones that carry the change. For each: what changed, why, and what to look at hardest.
3. **The rest:** one line on the files I can skim.

Then stay available for my questions while I review.

## 5. Follow CI and reviews

For any fix below, get back on the branch first: if the worktree is gone, add it again; if HEAD is detached, `git switch <branch>`. If I have the branch checked out elsewhere, ask me first.
Before asking me to push: re-verify, get the PR-update review from `${CLAUDE_SKILL_DIR}/../kit-build/review.md`, and tell me both results. After the push, free the branch again.

- In the desktop app, hand the PR to the app's PR tools, which watch CI and comments for you. Don't poll yourself. In a Claude Project thread, subscribe to the PR's activity. Elsewhere, run `gh pr checks <number> --watch` once, in the background.
- **CI fails:** read the failed log (`gh run view <run-id> --log-failed`), find the cause, fix it locally and commit. Then ask me before pushing.
- **Review comments:** read them (`gh pr view <number> --comments`, plus inline ones with `gh api repos/{owner}/{repo}/pulls/<number>/comments`). For each one, give your take. Fix the obvious ones, ask about the rest, commit, then ask me before pushing.
- Never reply on GitHub or resolve threads unless I ask.

## 6. Report

1. PR URL, base branch, draft or not.
2. CI status.
3. Open comments and your take on each.
4. What's waiting on me.
5. `Next: you review and merge. I run /kit-land when I see the merge; if I don't, tell me it's merged.`
