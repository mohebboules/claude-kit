---
name: kit-pr
description: Push the current branch, open its PR, then follow CI and review comments.
argument-hint: "[draft]"
disable-model-invocation: true
---

# /kit-pr

Running `/kit-pr` is my OK to push this branch once and open one PR for it. Every later push needs my OK again.
Never merge, approve or close a PR. Never push to the base or production branch. Never force-push.

## 1. Check

- On the base or production branch: stop.
- Uncommitted changes: ask what to do with them.
- PR target: the base branch, per the Git rules in CLAUDE.md. A `hotfix/` branch targets the production branch. If it's unclear, ask.
- Commits since the base (`git log --format='%h %an <%ae> %s' <base>..HEAD`, then the full messages): if any isn't authored as me, or carries Claude attribution (`Co-Authored-By: Claude`, "Generated with", session links), stop and tell me.
- If this branch didn't go through `/kit-build` or `/kit-fix` in this session, say so and ask whether to run `${CLAUDE_SKILL_DIR}/../kit-build/review.md` first. Skip this for a `docs/` branch.
- If a PR for this branch is already open: skip to step 4.

## 2. Write the PR

- **Title:** conventional and short, like `feat: add health check endpoint`.
- **Body:** follow `${CLAUDE_SKILL_DIR}/pr-body.md`. Take the evidence from the `/kit-build` or `/kit-fix` report.
- No attribution and no session links.

## 3. Push and open

- `git push -u origin <branch>`. If it's rejected, stop and tell me why. Don't force.
- Write the body to a temp file, then `gh pr create --base <base> --title "<title>" --body-file <file>`. Add `--draft` if the argument is `draft` (argument: $ARGUMENTS).
- Cloud session (no `gh pr`): `gh api repos/{owner}/{repo}/pulls -f base=<base> -f head=<branch> -f title="<title>" -F body=@<file>`, plus `-F draft=true` for a draft.
- Give me the PR URL.

## 4. Follow CI and reviews

- In the desktop app, hand the PR to the app's PR tools, which watch CI and comments for you. Don't poll yourself. In a Claude Project thread, subscribe to the PR's activity. Elsewhere, run `gh pr checks <number> --watch` once, in the background.
- **CI fails:** read the failed log (`gh run view <run-id> --log-failed`), find the cause, fix it locally, commit, and re-verify. Then ask me before pushing.
- **Review comments:** read them (`gh pr view <number> --comments`, plus inline ones with `gh api repos/{owner}/{repo}/pulls/<number>/comments`). For each one, give your take. Fix the obvious ones, ask about the rest, commit, then ask me before pushing.
- Never reply on GitHub or resolve threads unless I ask.

## 5. Report

1. PR URL, base branch, draft or not.
2. CI status.
3. Open comments and your take on each.
4. What's waiting on me.
5. `Next: you review and merge. Then /kit-land.`
