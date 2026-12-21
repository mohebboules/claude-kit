# claude-kit

My personal Claude Code setup: global rules, permission rules, and my workflow commands.
This repo is the source of truth. `~/.claude/` links to it.

## Contents
- `docs/setup-design.md` — the design: what goes where, setup order, costs.
- `global/CLAUDE.md` — global rules. Linked to `~/.claude/CLAUDE.md`. (Not at the repo root, so it doesn't load twice when working in this repo.)
- `settings.snippet.json` — attribution and permission rules, merged into `~/.claude/settings.json`.
- `skills/` — my commands `/kit-shape`, `/kit-architect`, `/kit-build`, `/kit-pr`, `/kit-land`, `/kit-fix`, `/kit-research`, `/kit-handoff`. Type `/kit` to list them. Claude can also start `kit-build`, `kit-fix`, `kit-pr` and `kit-land` when you name them in a message ("use kit-pr"), and `kit-land` when a PR it opened gets merged; the others only run when typed. Plus Matt Pocock's skills (MIT, see `licenses/`).
- `install.sh` — links `global/CLAUDE.md` and each skill folder into `~/.claude/`. Backs up anything it replaces. Doesn't touch `settings.json`.

## Install
```bash
git clone <this repo> ~/Documents/claude-kit
~/Documents/claude-kit/install.sh
```
Then merge `settings.snippet.json` into `~/.claude/settings.json`.

## Cloud sessions
Claude Projects and claude.ai/code don't read `~/.claude/`. There, Claude clones this repo and follows the files directly. The rules for that are in the "Cloud sessions" section of `global/CLAUDE.md`.

## Rules
- No secrets in this repo.
- One change at a time; every change is reviewed before it is committed.
