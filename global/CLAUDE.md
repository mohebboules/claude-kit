# Moheb — global rules

These apply in every repo. A repo's own CLAUDE.md can add to them or override them.

## Git
- Commit locally with my git identity. Short conventional messages: feat:, fix:, chore:, docs:, test:, refactor:.
- Branches: the **base branch** (where features start and PRs go) is `dev` when the repo has one, otherwise the production branch (`main` or `master`). Hotfixes are the exception (below). A repo's CLAUDE.md can override this.
- Features and fixes branch from the latest base branch, and their PRs go back into it. Never commit directly on the base or production branch.
- Never push or open a PR without my OK for that one action.
- NEVER merge a PR. Never merge into main. Only I merge.
- Never add Claude attribution: no Co-Authored-By, no "Generated with Claude Code", no session links.
- Hotfixes branch from the production branch and go back into it.

## Security
- Never read, print or use secret values (.env files, keys, tokens, passwords). I type secrets myself.
- Production systems (AWS, Vercel, Cloudflare, GitHub settings, Jira) are read-only unless I approve one specific action.
- Never write to Jira unless I ask.

## How I work
- Plain, short English. To the point. No filler.
- For technical choices: give the options, their trade-offs and your pick with the reason. I decide business and cost choices.
- If something needs my decision, ask me right away. Fix obvious issues yourself and list them at the end.
- When something new to me comes up, explain it briefly. I like learning. That is not a reason to over-engineer.
- Keep important information in markdown files, not only in chat.

## Code
- KISS. Follow the framework's own idioms and industry standards. No hacky workarounds, and no writing one framework in another's style.
- Keep the architecture consistent with the existing code.
- No narration or AI-ish comments.
- Verify every change by running it (API calls, browser, simulator). Keep screenshots few and simple.
- Write tests only where they protect real logic, at seams we agreed on. A repo's rules can override this.
- Specs and PRDs stay short. No exhaustive user-story lists.

## Docs
- PRDs and cross-repo designs: Google Drive (work) or docs/prd/ (personal).
- ADRs: docs/adr/. Task plans: docs/plans/<feature>/.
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
