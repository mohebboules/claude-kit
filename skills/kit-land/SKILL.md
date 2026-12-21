---
name: kit-land
description: "After the user merges a PR: follow the deploy read-only, check health, save learnings, clean up locally, list ticket moves and time to log. Use when the user names kit-land, or when a PR this session opened gets merged."
argument-hint: "[PR number; default: this branch's PR]"
---

# /kit-land

I've merged a PR. Follow it into production and close the loop.
**Read-only everywhere outside this repo.** Never re-run, cancel, redeploy, promote or roll back anything, and never change a setting. If something needs action, tell me the exact command and I run it.

PR: $ARGUMENTS (empty means the PR this session opened, else the PR for the current branch; if neither is clear, ask)

## 1. Confirm the merge

`gh pr view <pr> --json state,mergedAt,mergeCommit,baseRefName,headRefName,url`. If it isn't merged, stop. Cloud session: `gh api repos/{owner}/{repo}/pulls/<pr>`.

## 2. Follow the deploy

Find how this repo deploys: its `CLAUDE.md`, `.github/workflows/`, `vercel.json`, and similar files. Then follow it with read-only commands:

- **GitHub Actions:** `gh run list --commit <merge-sha>`, then `gh run watch <run-id>` once, in the background. On failure: `gh run view <run-id> --log-failed`. Cloud session: `gh api repos/{owner}/{repo}/actions/runs?head_sha=<merge-sha>`, then the jobs and logs endpoints of that run.
- **Vercel:** `vercel ls` or `vercel inspect <url>` to see the deployment state.
- **No automatic deploy** (mobile store releases, manual AWS steps): say so and skip to step 4.

## 3. Check health

- Use the health URL and checks from the repo's `CLAUDE.md`. If there are none, ask me once for the URL and suggest adding it to `CLAUDE.md`.
- `GET` requests only. Compare against before the deploy where you can: status, version or commit, response time.
- If it's failing or degraded: show the evidence, the likely cause in this PR, and the exact rollback or fix I could run. Then stop. A follow-up fix goes through `/kit-fix hotfix`.

## 4. Save learnings

- Save only what's non-obvious and useful next time to auto memory (project memory in a Claude Project thread): a gotcha, a quirk of this repo or its deploy, a wrong assumption we fixed. One fact per memory. Skip anything the code or git history already shows.
- A lesson that should be a **rule** belongs in `CLAUDE.md`. Propose the exact line, and don't edit it.

## 5. Clean up locally

Do this without asking, except where a line below says to ask.

- Remove a leftover worktree for this branch if it's clean (never `--force`). Check its ignored files first, as in step 3 of `kit-pr`. If this session runs inside it, leave it; the app handles it.
- In the main checkout, if the working tree is clean and no other session is using it: switch to the base branch, `git pull --ff-only`, then delete the merged branch with `git branch -d <branch>` (never `-D`). If git refuses, tell me why and leave it.
- Delete what this session created, or what the build report lists as still there: containers, volumes, images, networks, simulators, test `.env` files, scratch files. Anything else that looks left over: list it and ask.

## 6. Report

1. PR, merge commit, deploy status (with link).
2. Health: pass or fail, with the evidence.
3. Learnings saved, and any rule proposed for `CLAUDE.md`.
4. What you cleaned up, and anything still there.
5. **Tickets**, if the work has any: for each one, the status move I should make and the time to log. Base the time on the commits and this session, and say it's an estimate. Reading tickets is fine; never change one yourself.
6. Next: if `docs/plans/<feature>/` has tasks whose blockers are all done, name the next one: `/kit-build <NN>`.
