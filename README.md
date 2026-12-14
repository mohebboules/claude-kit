# claude-kit

My personal Claude Code setup: global rules, guard hooks, and my workflow commands.
This repo is the source of truth. `~/.claude/` links to it.

## Contents
- `docs/setup-design.md` — the design: what goes where, setup order, costs.
- `global/CLAUDE.md` — global rules. Linked to `~/.claude/CLAUDE.md`. (Not at the repo root, so it doesn't load twice when working in this repo.)
- `settings.snippet.json` — attribution, permission rules, hooks to merge into `~/.claude/settings.json`. *(not yet)*
- `hooks/` — guard scripts. Linked to `~/.claude/hooks/`. *(not yet)*
- `skills/` — `/shape`, `/design`, `/build`, `/ship`, `/land`, `/fix`, `/incident`, plus Matt Pocock's skills copied as hidden helpers (MIT). *(not yet)*
- `install.sh` — creates the links. *(not yet)*

## Rules
- No secrets in this repo.
- One change at a time; every change is reviewed before it is committed.
