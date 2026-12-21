# My Claude Code setup — design

Owner: Moheb · Written 14 Dec 2026 · Status: **proposal, nothing applied yet**

Docs were checked on 14 Dec 2026. Links are at the end. Items marked *(unverified)* were not confirmed in the docs.

---

## 1. Summary

1. **Rules go in one place:** a global `~/.claude/CLAUDE.md`. Today they are copied into about 15 repo memories.
2. **The rules that matter are enforced, not just hoped for:**
   - permission rules on your Mac;
   - branch protection on GitHub, the only thing that also stops cloud sessions and people.
3. **You use 6 commands of your own** (all start with `/kit-`; `/kit-incident` deferred): `/kit-shape`, `/kit-architect`, `/kit-build`, `/kit-pr`, `/kit-land`, `/kit-fix`. They run Matt Pocock's skills inside, copied as hidden helpers, and live in a private repo `claude-kit` that you can share.
4. **One session per task.** Worktrees for parallel tasks. Claude Projects later: personal projects first, work repos after the GitHub security review.
5. **Prefer CLIs with read-only credentials over MCP.** Use MCP only for Jira and Grafana, with read scopes.

---

## 2. Principles

| Need | Tool | Why |
|---|---|---|
| Claude should *know* a rule | CLAUDE.md | Loaded every session; cheap |
| Claude must *never* do something | Permission deny rule or GitHub setting | Enforced, whatever the model decides |
| A job you repeat | Skill (manual `/command`) | Same steps every time; costs no context until called |
| Knowledge about one repo | Repo `CLAUDE.md` | Committed, so your team gets it too |
| Learnings Claude picks up | Auto memory | Per repo, written by Claude |
| An ongoing stream of work | Claude Project | Coordinator plus parallel threads |

---

## 3. What goes where

| Place | Contents | Shared with |
|---|---|---|
| `~/.claude/CLAUDE.md` | Your personal rules: git, secrets, prod, style, tests, docs (live version: `global/CLAUDE.md`) | Only you; every local session |
| `~/.claude/settings.json` | `attribution: false`, deny/ask rules, default mode | Only you |
| `claude-kit` repo (private, GitHub) | Your 7 commands, Matt's copied skills, the source copy of CLAUDE.md, the settings snippet, and `install.sh` (links skills into `~/.claude/skills/`) | You, your other accounts, friends you invite |
| Repo `CLAUDE.md` | Stack, commands, architecture, repo-specific rules | Your team, through git |
| Repo `.claude/rules/*.md` | Path rules, e.g. `paths: lib/**` gets the Flutter rules | Your team |
| Repo `docs/adr/` | ADRs: one decision and why, permanent | Your team |
| Repo `docs/plans/<feature>/` | Implementation docs per task | Your team |
| Google Drive "Engineering" | PRDs, cross-repo designs, postmortems, onboarding guide, system map, **access inventory (restricted)** | Company |
| Jira | Ticket = short summary + acceptance criteria + link to the PRD | Company |
| Auto memory | Learnings only. **Not rules.** | Only you, per repo |
| Claude Project instructions | A copy of your core rules (cloud threads don't see `~/.claude/`) | Only you |

**Other documents worth having**, most useful first: the 8 Dec postmortem, an access inventory, a one-page system map, an onboarding guide (2 hires coming), runbooks (deploy, rollback, incident), and an OpenAPI contract between backend and mobile.

---

## 4. Workflows: 7 commands

You use **only your own 7 commands**. Each one runs the right Matt skills inside, plus your steps. It stops whenever a decision is yours, and ends with one line: "Next: `/x` when ready." Everything else is plain chat. Claude loads knowledge skills on its own.

**Who starts them** (changed 21 Dec): Claude can start `/kit-build`, `/kit-fix`, `/kit-pr` and `/kit-land` when you name them, so "use kit-pr" also works in Project threads. Their short descriptions load in every session. `/kit-pr` pushes once after you approve the brief, if the checks pass and the review is clean; otherwise only after you type it or write "open the PR". `/kit-land` also starts when a PR the session opened gets merged. The others stay **manual only** (`disable-model-invocation: true`) and cost no context until called.

| Command | When | What it does inside | Stops for you |
|---|---|---|---|
| `/kit-shape` | New idea | Organizes and critiques your notes (incl. "don't build it") → grills you on business choices only (Matt `grilling` + `domain-modeling`) → one-page PRD (`shape/prd.md`, max 7 user stories, no technical choices) → frozen. Branch `docs/<feature>`. Personal: `docs/prd/` committed. Work: PRD file handed to you for Drive | Every business choice; PRD sign-off |
| `/kit-architect` | PRD frozen | Reads code and ADRs → 2–3 options (effort, running cost, lock-in, security, fit) + my pick → you choose → `grilling` on remaining technical decisions → ADRs (`docs/adr/`) → draft tasks with test seams → fresh reviewer subagent; Claude fixes what it agrees with → you approve → task docs in `docs/plans/<feature>/` (README + one file per task: criteria, seams, verify-by) → commit on `docs/<feature>` | Option choice; money decisions; reviewer points it can't settle; plan approval |
| `/kit-build <task>` | Starting a task | Task = number (`docs/plans/*/NN-*.md`), path or description → short grilling for a new story → brief, wait for your OK → feature branch if on `main` → implement (tests via `tdd` only at agreed seams) → local commits, no attribution → verify each acceptance criterion locally (endpoints on the running app / Playwright / iOS Simulator; 1–3 screenshots) → review: 3 parallel subagents (Standards incl. your CLAUDE.md rules, Spec, Risk = bugs + security) → fixes obvious issues → cleanup → report → opens the PR if everything is green (else stops with a draft) | The brief; unagreed seams; decisions found during build or review; final report |
| `/kit-pr` | Runs by itself after a green build; or you type it | Checks branch, base and commits (no attribution) → PR body (Matt `pr` template, or the repo's own template) with evidence → push once + `gh pr create` (`/kit-pr draft` for a draft) → frees the worktree → walks you through the review → desktop app watches CI and comments → fixes CI failures and obvious comments locally | Every later push; comments it doesn't agree with; never replies on GitHub |
| `/kit-land` | After **you** merge | Confirms the merge → follows the deploy read-only (GitHub Actions, Vercel; says so when there is no auto deploy) → `GET`-only health check (URL from the repo's CLAUDE.md) → saves non-obvious learnings to auto memory, proposes rules for CLAUDE.md → switches to base, pulls, `git branch -d`, deletes leftovers → lists ticket moves and time to log → names the next unblocked task | Any failure: evidence + the exact command for you to run; never acts on prod |
| `/kit-fix` | Bug; `/kit-fix hotfix <bug>` for prod | Branch (`fix/` or, for hotfix, `hotfix/` from latest `origin/main`) → diagnose locally with `diagnosing-bugs` (prod/staging read-only) → root cause + proposed fix → smallest fix, regression test only at a correct seam → verify and review as in `/kit-build` → report → opens the PR if everything is green | Root cause before fixing; final report |
| `/kit-incident` | Something wrong in prod | **Deferred (14 Dec)** until read-only credentials exist (step 12): an investigation would otherwise run on your admin logins. Until then: a plain session, "investigate, read only", plus `diagnosing-bugs` | — |

Use Matt's skills directly only for these: `/kit-research` (spike, findings in markdown) and `/kit-handoff` (session too long → fresh session).

Later, when needed: `/jira` (tickets from task docs, only when you say), `/release` (mobile release checklist), `/sweep` (security sweep, separate design).

### 4.1 A normal day
- **Morning:** the scheduled sweep report is waiting as a markdown file. Read it.
- **Planning:** a session in the repo → `/kit-shape` with your rough notes → answer the questions → PRD → `/kit-architect` → pick an option → task docs. Close the session.
- **Building:** a new session per task (Worktree toggle on for parallel tasks) → `/kit-build 01` → approve the brief → read the report and the PR walkthrough → "change X", or merge.
- **Later:** CI fails or a reviewer comments → in the same session, "fix the CI failure". You merge on GitHub → `/kit-land` runs when the session sees the merge, or when you say so.
- **Interrupted by a bug:** new session → `/kit-fix`. The feature session stays clean.

### 4.2 Example: auth for a new project
1. `/kit-shape`: you decide on social login, MFA, session length, recovery. PRD out.
2. `/kit-architect`: for example NestJS JWT + refresh vs Cognito vs Clerk on cost, lock-in and effort → you pick → ADR → plan review → 4–6 task docs.
3. Per task, in a new session: `/kit-build 01` → you approve the brief → PR opens → you merge → `/kit-land`.

---

## 5. Matt Pocock base: copied, not installed (done 14 Dec, v1.3.1)

Matt's skills are MIT-licensed. His `LICENSE` is in `licenses/`, and the `pr` credits file is kept. The first commit (`chore: vendor ... unchanged`) is his exact text, so `git diff` against it shows every change you made.

**Split by type** (decided 14 Dec):

| Type | Skills | How they sit |
|---|---|---|
| Knowledge | grilling, domain-modeling, tdd, diagnosing-bugs, codebase-design | Hidden skills (`user-invocable: false`). Not in your menu; Claude uses them in plain chat too |
| Process | to-spec, to-tickets, implement, code-review, pr | Plain files inside the command that uses them. They never fire alone and cost no context |
| Direct | research, handoff | Manual commands (`disable-model-invocation: true`) |

Why process skills are files: Matt marks most of them manual-only, and a manual-only skill can't be started by another skill. A skill named `code-review` would also replace the built-in `/code-review`.

Dropped: improve-codebase-architecture (no command uses it; add it later if wanted).

**Your overrides go into the files when each command is written (step 8):** short specs, no long user-story lists; TDD only at agreed seams; tracker is local markdown in `docs/plans/<feature>/`, Jira only when you say. Matt's references to `/setup-matt-pocock-skills` and `.scratch/` get replaced then.

**Updates:** none arrive by surprise. About once a quarter, compare https://github.com/mattpocock/skills with the vendored commit and pull what you want.

### 5.1 `claude-kit` layout
```
claude-kit/
  global/CLAUDE.md          → linked to ~/.claude/CLAUDE.md
  skills/                   → each folder linked to ~/.claude/skills/<name>
    kit-shape/      SKILL.md  prd.md
    kit-architect/  SKILL.md  tasks.md
    kit-build/      SKILL.md  review.md
    kit-pr/         SKILL.md  pr-body.md
    kit-land/  kit-fix/       SKILL.md
    grilling/ domain-modeling/ tdd/ diagnosing-bugs/ codebase-design/   (hidden)
    kit-research/ kit-handoff/  (manual)
  licenses/                 Matt's MIT license
  settings.snippet.json     deny/ask rules, attribution
  install.sh                links everything; backs up anything it replaces to ~/.claude/kit-backup-<time>/; never touches settings.json
```
- A folder without `SKILL.md` is ignored by Claude, so command folders can be linked before they're written.
- **Names:** all commands start with `kit-` (decided 14 Dec), so typing `/kit` lists them together. Avoided: `/ship` is reserved by a built-in (a custom one won't load), `/design` would replace the built-in Claude Design command, and `code-review` would replace the built-in `/code-review`. ([Docs](https://code.claude.com/docs/en/skills.md))
- **Another account or a friend:** clone the repo and run `install.sh`.
- **Rule:** the repo holds no secrets.

---

## 6. Enforcement: permissions, GitHub

### 6.1 Permission rules (`~/.claude/settings.json`)
Rules are checked in this order: **deny → ask → allow**, and the first match wins. Deny and ask rules hold in every mode, including auto. Draft in Appendix B.

| Rule | What it covers |
|---|---|
| **Deny** | Secrets: `.env*` (except `.env.example`), `*.pem`, `*.p8`, `*.p12`, `*.key`, `~/.ssh/**`, `~/.aws/credentials`, `~/Documents/kiroDev/keys/**` |
| **Deny** | Merging: `gh pr merge`, `git push` to `main`/`master`, force push |
| **Deny** | Prod writes: `vercel deploy/promote/rollback/env add/rm`, `wrangler deploy/delete`, `gh secret`, `gh repo edit`, write calls through `gh api` |
| **Ask** | `git push`, `gh pr create`. That ask is your per-action OK, and the app enforces it |
| **Allow** | Read-only commands (git status/diff/log, `gh pr view/checks`, tests, lint, build) to cut prompts. Run `/fewer-permission-prompts` once to find them |

**Known gap:** a Read deny rule also covers `cat`, `head` and `sed` on that file, but not `grep -r` or a script that opens the file. The sandbox (6.4) would close it; for now we accept the gap.

### 6.2 Hooks: none for security (decided 14 Dec)
We tried four bash guard hooks and removed them:
- **They can't do the job.** Regex can't fully parse shell; four security-review rounds each found a new bypass.
- **They broke normal work.** They blocked ordinary edits and jq commands that only mentioned a pattern.
- **They don't run in cloud sessions or Project threads.**

What replaced them:
- **Git:** deny rules for `git reset --hard`, `git clean`, `git branch -D`, `--no-verify` (plus the merge and push rules above).
- **Attribution:** `attribution: false` + the global rule.
- **Prod writes:** deny rules + read-only credentials (step 12).
- **Secrets:** Read deny rules; the sandbox (6.4) if you want the `grep -r` gap closed.

**Hooks are still fine for automation where a miss costs nothing:** a formatter after edits, a notification when a long task ends, context at session start.

### 6.3 GitHub (you do this in GitHub, not Claude)
- **Branch protection / rulesets on `main`** for every active repo: PR required, 1 approval from you (CODEOWNERS), no force push, no deletion.
- This is the only control that also covers **cloud sessions, Project threads (no hooks there), and people.**
- Later, with the security work: signed commits.

### 6.4 Permission mode
- **Default for local dev sessions: auto mode.** A classifier approves safe actions; your deny and ask rules still apply.
- **Never use `bypassPermissions`.**
- **Sandbox (`/sandbox`):** limits Bash file access and network at the OS level. **Optional** (step 5b): try `/sandbox` on one repo and keep it if it doesn't get in the way. It reuses your Read deny rules at the OS level, so `grep -r` can't read `.env`. Costs: network prompts for new sites; it hides `~/.aws` and `~/.ssh` by default (Claude Code 2.1.341+), which would need allowing for read-only AWS checks. The docs say it is not a full security boundary.

---

## 7. Sessions in the desktop app

- **One session per task.** Not one long session for incident, planning and debugging together. Use `/kit-handoff` when a session gets long.
- **Worktree toggle** for parallel tasks in one repo. Each gets its own branch and folder under `.claude/worktrees/`.
- **`/btw` side chat** (Cmd+;) for a quick question that shouldn't pollute the task.
- **Side sessions:** Claude can start, message and read other local sessions. Use this for spin-off work ("also fix X") so the main task stays clean.
- **Incident and planning notes** become files (section 3), not chat.

---

## 8. Memory

| | Auto memory | Claude Project memory | claude-mem plugin |
|---|---|---|---|
| Where | Your Mac, per repo | Anthropic cloud, per Project | Your Mac, local database + worker |
| Written by | Claude | Claude (threads) | Automatically, every session |
| Use for | Learnings about one repo | Learnings about one product | — |
| Verdict | Keep, but **no rules in it** | Use with Projects | **Turn off.** Overlaps auto memory and records everything sessions see, incident and prod details included |

**Cleanup:** delete the copied rule files ("never-commit", "no-claude-attribution", "no-ai-ish-comments", "kiss", "no-tests") from the repo memories once global CLAUDE.md is live. Also delete the stale ones ("no simulator runs", "never commit").

---

## 9. Plugins: cleanup (done 14 Dec)

A plugin that is off costs nothing and stays installed. "Off" is the shelf.

| Group | Plugins | How |
|---|---|---|
| Always on | code-review, security-guidance, typescript-lsp, context7, feature-dev | User level (mattpocock-skills uninstalled 14 Dec after copying) |
| On in one repo | vercel, medusa-dev | `claude plugin enable <id> --scope local` inside the repo. Writes the gitignored `.claude/settings.local.json`; overrides user "off". Desktop worktrees read the main checkout's settings |
| Shelf | figma, design-research, design, marketing, superpowers, claude-mem, codex, example-skills, ui-ux-pro-max, andrej-karpathy-skills, warp | Off. Need one: **+ → Plugins** in the session (reloads at once), or `claude plugin enable <id>` then `/reload-plugins`. It stays on everywhere until you turn it off |

- Turned off 14 Dec: about 17k tokens less in every session (from `claude plugin details`).
- There is no per-session switch in the desktop app, and plugin skills can't be hidden one by one.
- Backup: `~/.claude/settings.json.bak-2026-12-14-plugins`.
- codex off (your decision, 14 Dec): it sent code to OpenAI. claude-mem's background worker stopped too.
- Upwork connector: not needed. You remove it on claude.ai → Settings → Connectors (Claude can't).

Docs: [scopes](https://code.claude.com/docs/en/plugins/loading.md) · [/reload-plugins](https://code.claude.com/docs/en/plugins/cli-reference) · [worktrees](https://code.claude.com/docs/en/worktrees.md)

---

## 10. CLIs and MCP

Use a CLI with read-only credentials where one exists: it costs little context, and the provider enforces it. Use MCP only for SaaS data that has no good CLI.

| System | Use | Read-only how | Setup cost |
|---|---|---|---|
| GitHub | `gh` CLI | Deny/ask rules (your `gh` login has full rights). Optional: GitHub MCP with `X-MCP-Readonly: true` | Free |
| AWS | `aws` CLI, read-only profile | IAM: `ViewOnlyAccess` or `SecurityAudit` (`ReadOnlyAccess` can read S3 data) | Free |
| Vercel | `vercel` CLI | No read-only token or MCP mode exists → deny rules | Free |
| Cloudflare | `wrangler` / API | API token with read scopes only | Free |
| Jira | Atlassian Rovo MCP | Grant only read + search scopes | Free |
| Grafana | `mcp-grafana` | `--disable-write` + Viewer service account | Free |

MCP tools load on demand (tool search), so idle servers cost little context. You type every credential yourself; Claude never sees the values.

---

## 11. Scheduled tasks

| | Desktop (local) | Cloud (`/schedule`) |
|---|---|---|
| Runs on | Your Mac; app open and Mac awake | Anthropic cloud; Mac can be off |
| Credentials | Your local read-only CLI logins | Stored with the cloud task → **credentials in the cloud** |
| Min interval | Hourly in the form | 1 hour |
| Status | Available | Research preview |

**Proposal:** the morning security sweep runs as a **Desktop local task**: read-only, with your local credentials, writing a markdown report. It's designed separately in the security work. It costs plan usage per run *(exact accounting unverified)*.

---

## 12. Subagents and workflows

| Feature | Use when | Cost |
|---|---|---|
| Subagent | Fresh eyes (plan review in `/kit-architect`, two-axis review in `/kit-build`), noisy searches | Same usage limits; extra tokens per agent |
| Agent teams | Skip | Experimental; "significantly more tokens" |
| Workflows / ultracode | Codebase-wide sweeps, big migrations, only when you ask | Burns usage limits fast |

---

## 13. Claude Projects

- **What it is:** a coordinator chat that starts parallel threads, each with its own context. Threads can ask you questions ("Waiting on you"). Instructions go up to 16k characters, plus project memory.
- **Cost:** no extra charge; it uses plan usage.
- **Availability:** waitlist on Max.
- **Limits that touch your rules:**
  - cloud threads don't get `~/.claude/` (rules, skills);
  - **repo hooks and settings don't run in Project threads**;
  - it needs the **Claude GitHub App on every repo** it clones;
  - local threads need Remote Control turned on for that folder.
- **Proposal:**
  1. Join the waitlist.
  2. First project: one personal product (e.g. Fundship). Paste the core rules into the project instructions.
  3. Work projects (Kiro Travel, AinPark, CTO-Security) only after branch protection is on and you've reviewed the GitHub App permissions.

---

## 14. Plans (prices from claude.com, 14 Dec 2026)

| Plan | Price / month | Notes |
|---|---|---|
| Pro | $20 | What your developers have |
| **Max** | $100 | 5× Pro. What you have |
| Ultra | $200 | Former Max 20×; 10× Pro weekly, no 5-hour limit (verified accounts) |
| Team Standard seat | $25 ($20/yr) | Claude Code included; 1.25× Pro |
| Team Premium seat | $125 ($100/yr) | 6.25× Pro |

What matters for you:
- **Data:** on Pro, Max and Ultra, check that "help improve Claude" (training) is **off**. With it off, retention is 30 days; with it on, up to 5 years. Team uses commercial terms: no training.
- **Team adds:** managed settings (push your deny rules to everyone), usage analytics, and an Owner switch for Projects.
- **Your choice:** you said this is personal, not a company asset. You can hold a personal Max and a Team seat on different emails. **No decision needed now.**

---

## 15. Setup order

Each step is one change, done only after your OK.

| # | Step | Who | Cost |
|---|---|---|---|
| 1 | `attribution: false` in `~/.claude/settings.json` | Claude, after your OK | Free |
| 2 | Write global `~/.claude/CLAUDE.md` (Appendix A) | Claude, after your OK | Free; ~1–2k tokens per session |
| 3 | Deny/ask/allow rules (Appendix B) | Claude, after your OK | Free |
| 4 | ~~Hooks~~: tried, then removed (6.2); git rules moved into deny rules ✅ | — | — |
| 5 | ~~Branch protection~~ Set aside 14 Dec: not part of the Claude setup | **You**, in GitHub | Free |
| 5b | Sandbox (optional): `/sandbox` on one repo | Claude, after your OK | Free; network prompts |
| 6 | ~~Plugin cleanup~~ Done 14 Dec (12 off; vercel and medusa per repo still to do) | Claude, after each OK | Free; less context |
| 7 | ~~Copy Matt's skills, write `install.sh`~~ Done 14 Dec | Claude | Free |
| 8 | ~~Write the commands~~ Done 14 Dec: `/kit-shape`, `/kit-architect`, `/kit-build`, `/kit-pr`, `/kit-land`, `/kit-fix`. `/kit-incident` deferred to after step 12. Try the flow on a real task | Claude | Plan usage; `/kit-architect` and `/kit-build` use subagents |
| 9 | ~~Run `install.sh`, uninstall the Matt plugin~~ Done 14 Dec. Re-run `install.sh` after adding a new skill folder | Claude | Free |
| 10 | Repo CLAUDE.md: add a short **Workflow** section per repo (base and production branch, deploy, health URLs, how to verify locally). **Later, by you**: each repo's CI/CD differs. Until then: base is `dev` if it exists, else `main`/`master` | You, later | Free |
| 11 | ~~Memory cleanup~~ Done 14 Dec, local memory only: the 9 "never commit" memories that contradicted the commit rule moved to `~/.claude/memory-backup-2026-12-14/` (originals of edited files there too); 5 others trimmed. Other duplicates: clean as you go (`/memory` in a session) | Claude | Free |
| 12 | Read-only credentials: AWS profile, Cloudflare token, Jira MCP, Grafana MCP | **You** create them | Free |
| 13 | Morning sweep scheduled task | Separate design | Plan usage |
| 14 | Claude Projects: waitlist, personal project first | You | Plan usage |
| 15 | Plan decision (Max / Ultra / Team) | **You** | $ |

---

## 16. Features that could break your rules

| Feature | Risk | Mitigation |
|---|---|---|
| Desktop app | Injects "add Co-Authored-By" instructions | `attribution: false` (confirmed: the app switched its instruction) + global rule |
| superpowers | Offers to merge locally | Turn off; `git merge` deny rule |
| Matt `implement` (copied) | Commits by itself | Allowed now; attribution off |
| Copied Matt skills | Upstream fixes don't arrive on their own | Compare with his repo about once a quarter |
| Project threads / cloud | No hooks, no `~/.claude` rules | Branch protection; rules in project instructions |
| Claude GitHub App | Write access to the org | Only after review; personal repos first |
| Vercel MCP | No read-only mode | Use the CLI + deny rules |
| codex plugin | Code goes to OpenAI | Off unless you choose it |
| claude-mem | Records everything, incident details included | Off |
| Auto mode | Classifier decides | Deny and ask rules still win |

---

## 17. Open decisions (yours)

1. ~~codex plugin~~ Off (14 Dec).
2. Ultra vs Max: only if you hit limits.
3. Team plan for the company: later, separate decision.
4. Sandbox: optional; try on one repo (step 5b).

---

## Appendix A — first draft of the global rules (live version: `global/CLAUDE.md`)

```markdown
# Moheb — global rules

## Git
- Commit locally on feature branches with my git identity. Short conventional messages (feat:, fix:, chore:, docs:, test:, refactor:).
- Never push or open a PR without my OK for that one action.
- NEVER merge a PR. Never merge into main. Only I merge.
- Never add Claude attribution (no Co-Authored-By, no "Generated with").
- Hotfixes branch from main and PR into main.

## Security
- Never read, print or use secret values (.env, keys, tokens, passwords). I type secrets myself.
- Production (AWS, Vercel, Cloudflare, GitHub settings, Jira) is read-only unless I approve one specific action.
- Never write to Jira unless I ask.

## How I work
- Plain, short English. To the point.
- Give options with trade-offs and your pick; I decide business and cost choices.
- Ask me immediately when something needs my decision; fix obvious issues and tell me at the end.
- Important information goes in markdown files, not only chat.

## Code
- KISS. Follow the framework's own idioms and industry standards; no hacky workarounds.
- Keep architecture consistent with the existing code.
- No narration or AI-ish comments.
- Verify every change by running it. Write tests only where they protect real logic, at agreed seams. Repo rules can override.
- Specs and PRDs: short. No exhaustive user-story lists.

## Docs
- PRDs and cross-repo designs: Google Drive (work) or docs/prd (personal).
- ADRs: docs/adr/. Task plans: docs/plans/<feature>/.
- Task tracking: local markdown in docs/plans/. Jira only when I ask.
```

## Appendix B — first draft of the permission rules (live version: `settings.snippet.json`)

```json
{
  "attribution": false,
  "permissions": {
    "deny": [
      "Read(//**/.env)", "Read(//**/.env.*)", "Read(!//**/.env.example)",
      "Read(//**/*.pem)", "Read(//**/*.p8)", "Read(//**/*.p12)", "Read(//**/*.key)",
      "Read(~/.ssh/**)", "Read(~/.aws/credentials)", "Read(~/Documents/kiroDev/keys/**)",
      "Bash(gh pr merge *)", "Bash(git push --force *)", "Bash(git push * main)", "Bash(git push * master)",
      "Bash(vercel deploy *)", "Bash(vercel promote *)", "Bash(vercel rollback *)", "Bash(vercel env *)",
      "Bash(wrangler deploy *)", "Bash(wrangler delete *)", "Bash(gh secret *)", "Bash(gh repo edit *)"
    ],
    "ask": ["Bash(git push *)", "Bash(gh pr create *)"]
  }
}
```

---

## Doc links
- Projects: https://code.claude.com/docs/en/claude-projects.md
- CLAUDE.md, rules, auto memory: https://code.claude.com/docs/en/memory.md
- Settings (attribution): https://code.claude.com/docs/en/settings-reference.md#attribution
- Skills: https://code.claude.com/docs/en/skills.md
- Hooks: https://code.claude.com/docs/en/hooks.md · guide: https://code.claude.com/docs/en/hooks-guide.md
- Permissions: https://code.claude.com/docs/en/permissions.md · modes: https://code.claude.com/docs/en/permission-modes.md · sandbox: https://code.claude.com/docs/en/sandboxing.md
- Plugins and marketplaces: https://code.claude.com/docs/en/plugins/install.md · https://code.claude.com/docs/en/plugins/marketplace-reference.md
- Cloud sessions: https://code.claude.com/docs/en/claude-code-on-the-web.md · https://code.claude.com/docs/en/cloud-environments.md
- Desktop app: https://code.claude.com/docs/en/desktop.md · iOS simulator: https://code.claude.com/docs/en/desktop-ios-simulator.md
- Scheduled tasks: https://code.claude.com/docs/en/desktop-scheduled-tasks.md · https://code.claude.com/docs/en/routines.md
- Subagents: https://code.claude.com/docs/en/sub-agents.md · workflows: https://code.claude.com/docs/en/workflows.md
- MCP: https://code.claude.com/docs/en/mcp
- Plans: https://claude.com/pricing · Team: https://support.claude.com/en/articles/9266767-what-is-the-team-plan · data: https://code.claude.com/docs/en/data-usage
- Matt Pocock skills: https://github.com/mattpocock/skills
- GitHub MCP read-only: https://github.com/github/github-mcp-server · Grafana: https://github.com/grafana/mcp-grafana · Atlassian: https://support.atlassian.com/atlassian-rovo-mcp-server/docs/supported-tools/
