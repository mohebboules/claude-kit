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

## Tools
- graphify (`~/.claude/skills/graphify/SKILL.md`): any input to knowledge graph. Trigger: `/graphify`. When I type `/graphify`, use the installed graphify skill before doing anything else.
