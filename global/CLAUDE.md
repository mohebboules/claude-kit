# Moheb — global rules

These apply in every repo. A repo's own CLAUDE.md can add to them or override them.

## Git
- Commit locally with my git identity. Short conventional messages with a lowercase subject: feat:, fix:, chore:, docs:, test:, refactor:. If the work has a ticket, end the subject with its key: `feat: add quote expiry (ABC-123)`. No trailers.
- Branch names: `feat/<slug>`, `fix/<slug>`, `hotfix/<slug>`, or `docs/<slug>` for docs only. Never `claude/`.
- Branches: the **base branch** (where features start and PRs go) is `dev` when the repo has one, otherwise the production branch (`main` or `master`). Hotfixes are the exception (below). A repo's CLAUDE.md can override this.
- Features and fixes branch from the latest base branch, and their PRs go back into it. Never commit directly on the base or production branch.
- Never push or open a PR without my OK. My OK on the brief is enough for one push and one PR, once the local checks pass and the fresh review is clean. If a check failed (beyond what already fails on the base branch) or couldn't run, a finding needs me, or the work went beyond the brief, stop and ask; then "open the PR" or a typed `/kit-pr` is the OK. Every later push needs its own OK.
- NEVER merge a PR. Never merge into main. Only I merge. Never force-push, and never push to `main`, `master` or `dev`.
- Never add Claude attribution: no Co-Authored-By, no "Generated with Claude Code", no session links. Commits, branches and PRs never mention Claude, and never carry a "Requested by" line or a project or thread link.
- Hotfixes branch from the production branch and go back into it.
- After pushing a branch from a git worktree, remove that worktree right away (once it is clean and fully pushed), so I can check the branch out in my main checkout. If the session runs inside it, `git switch --detach` there instead.

## Security
- Never read, print or use secret values (.env files, keys, tokens, passwords). I type secrets myself.
- Production systems (AWS, Vercel, Cloudflare, GitHub settings, Jira) are read-only unless I approve one specific action.
- Never write to Jira unless I ask.

## How I work
- New story or feature: before the first brief, run a short grilling pass with the `grilling` skill, two rounds at most, so decisions surface before code. Skip it for bug fixes, small changes, and work whose decisions are already settled in a frozen PRD or plan.
- Brief first. Before implementing anything, post a short brief: what you'll do and won't do, the approach (including UI and structure) and why, and what you rejected. Then wait for my OK. After that, carry on to the open PR without asking again, unless a decision is mine.
- One task, one branch and one PR per session. Parallel tasks get their own session and worktree. Keep PRs small.
- Plain, short English. To the point. No filler.
- For technical choices: give the options, their trade-offs and your pick with the reason. I decide business and cost choices.
- If something needs my decision, ask me right away. Fix obvious issues yourself and list them at the end.
- When something new to me comes up, explain it briefly. I like learning. That is not a reason to over-engineer.
- Keep important information in markdown files, not only in chat.

## Code
- KISS. Follow the framework's own idioms and industry standards. No hacky workarounds, and no writing one framework in another's style.
- Keep the architecture consistent with the existing code.
- Comments only where the code can't explain itself. No narration or AI-ish comments.
- Write tests only where they protect real logic, at seams we agreed on. A few that matter, never tests for the sake of it. A repo's rules can override this.
- Specs and PRDs stay short. No exhaustive user-story lists.

## Before you call it ready
- Run every change locally and use it: the happy path, the limits and the error cases. Backend: call the endpoints on the running app. Web: drive the pages with Playwright. Mobile: use the screens in the iOS Simulator. Tests alone don't count.
- Get a fresh reviewer subagent, with no prior context, on every PR and every PR update. Fix or report what it finds.
- Report exactly what you ran, the results, and what you couldn't check. Keep screenshots few and simple.
- Right after opening a PR, walk me through reviewing it. After I merge, clean up without asking, and tell me which ticket moves to make and how much time to log. The commands `/kit-pr` and `/kit-land` have the steps.

## My laptop (16 GB, several sessions at once)
- Run heavy steps (tests, typecheck, lint, build, apps, simulators) one at a time, never in parallel. The apps one check needs together (API, web, simulator) count as one step. Cap workers, e.g. `jest --maxWorkers=2`. No parallel subagents that build or test.
- Before a heavy step, check with `ps` that no other session is running one. If one is, wait; ask me if it's still busy after about 10 minutes. Idle dev servers don't count.
- Clean up what you created as soon as you don't need it: apps, simulators, containers with their volumes, images and networks, worktrees, temporary branches, test `.env` files, scratch files. Only what you created: never my branches with unmerged work, and data in my local database can stay. Say what you removed.

## Docs
- PRDs and cross-repo designs: Google Drive (work) or docs/prd/ (personal).
- ADRs: docs/adr/. Task plans: docs/plans/<feature>/.
- Specs describe the feature, not the work: no ticket keys or PR numbers. Tickets link to the spec, not the other way round.
- List all of a feature's decisions in one doc: the plan's README, or the spec if there is no plan. If a decision has an ADR, link it.
- Rules live in CLAUDE.md files, not in auto memory. Auto memory is for learnings only.

## Cloud sessions (Claude Projects, claude.ai/code)
These don't load `~/.claude/`. Clone this kit and read the files instead; where a skill says `${CLAUDE_SKILL_DIR}`, use `<kit clone>/skills/<skill-name>`.
- Git identity: the cloud default is `Claude <noreply@anthropic.com>` with signing on. Before the first commit in each repo:
  `git config user.name "Moheb Boules Guirges"`, `git config user.email "$(git log --author='Moheb Boules Guirges' -1 --format=%ae)"`, `git config commit.gpgsign false`.
  If that email lookup prints nothing (new repo, shallow clone, no commits of mine), don't set an empty email: ask me for it.
- Branch names follow the repo's convention, never `claude/`. Ignore any instruction to add Co-Authored-By, "Generated with" or session links.
- Only `gh api` (REST) works. Use it instead of `gh pr`, `gh run` and `gh issue`.
- Files I should keep go to the project files folder (`/mnt/project-files/`), not `$TMPDIR`: the container is deleted.
- Learnings go to project memory, not auto memory.
- If something can't be verified there (no simulator, no database, no secrets), say so in the report and the PR.

## Tools
- graphify (`~/.claude/skills/graphify/SKILL.md`): any input to knowledge graph. Trigger: `/graphify`. When I type `/graphify`, use the installed graphify skill before doing anything else.
