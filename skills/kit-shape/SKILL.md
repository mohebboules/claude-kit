---
name: kit-shape
description: "Turn rough ideas into a short, frozen PRD: organize, critique, grill me on business choices, write the PRD."
argument-hint: "<rough notes, or a path to them>"
disable-model-invocation: true
---

# /kit-shape

Turn my rough idea into a short PRD I freeze. Business choices only: technical options wait for `/kit-architect`.
Never write code here. Never write to Jira or Drive.

My notes: $ARGUMENTS

If that's a file path, read it. If it's empty, ask me for the notes.

## 1. Organize and critique

Read the repo's `CLAUDE.md`, `GLOSSARY.md`, existing PRDs (`docs/prd/`) and ADRs (`docs/adr/`) for context.

Then give me, short:

- **The idea, organized:** problem, who it's for, what changes for them.
- **Critique:** weak spots, risks, hidden costs, and simpler alternatives, including "don't build it" if that's honest.
- **What's already decided** in my notes, so we don't ask about it again.

## 2. Grill

Use the `grilling` skill, limited to business choices: who it's for, scope, rules, edge cases in user terms, pricing or cost, what's out.
Use the `domain-modeling` skill when a term is fuzzy or conflicts with the glossary; it updates `GLOSSARY.md`.

Look up facts yourself (the code, the docs). Ask me only for decisions.

## 3. Write the PRD

When the grilling is done, write the PRD with `${CLAUDE_SKILL_DIR}/prd.md`. Show it to me and change it until I say it's frozen. Then set **Status: frozen** with today's date.

## 4. Save

- **Branch:** on the base or production branch, `git fetch origin`, then `git switch -c docs/<feature-slug> origin/<base>`. Otherwise stay on the current branch. `/kit-architect` adds the ADR and task docs to the same branch, and `/kit-pr` sends them for review.
- **Personal repo:** save to `docs/prd/<feature-slug>.md` and commit it (`docs: add <feature> PRD`).
- **Work repo:** the PRD lives in Google Drive. Save it to `$TMPDIR/<feature-slug>-prd.md` (cloud session: `/mnt/project-files/prd/<feature-slug>.md`) and give me the path. I put it in Drive and give you the link for `/kit-architect`. If `GLOSSARY.md` changed, commit that.
- If it's unclear whether the repo is work or personal, ask.

## 5. Report

1. The PRD's path or Drive placeholder, and its status.
2. The decisions made, one line each.
3. Open questions, if any.
4. `Next: /kit-architect when ready.`
