---
name: kit-architect
description: "Turn a frozen PRD into a design: options and trade-offs, my choice, ADR, independent plan review, task docs."
argument-hint: "<PRD path, or paste the PRD>"
disable-model-invocation: true
---

# /kit-architect

Turn a frozen PRD into an agreed design and task docs that `/kit-build` (or a developer) can pick up.
Never write code here. Never write to Jira or Drive.
Decisions that cost money (a paid service, a bigger plan, new infrastructure) are mine: give the cost and wait.

PRD: $ARGUMENTS

## 1. Load the PRD

- A path: read it. Pasted text: use it. A Drive link you can't open: ask me to paste the PRD.
- Nothing given: look for the newest PRD in `docs/prd/` on this branch, and confirm it with me.
- If its status isn't **frozen**, say so and ask whether to go on.

## 2. Understand the code

Read the repo's `CLAUDE.md`, `GLOSSARY.md` and all ADRs in `docs/adr/`. Map the parts of the codebase this touches: architecture, conventions, similar features, tests, deploy setup. For a wide search, use an Explore subagent and keep only its conclusions.

## 3. Options

For the main technical decision, give me 2–3 real options. For each:

- how it works, in a few lines;
- effort, running cost, lock-in, security, fit with the existing architecture;
- what would make it the wrong choice.

Then give your pick and why. Use the `codebase-design` vocabulary when the question is module shape or seams.
Wait for my choice. Then settle the remaining technical decisions with the `grilling` skill.

## 4. ADR

Write an ADR for each decision that passes the test in `${CLAUDE_SKILL_DIR}/../domain-modeling/ADR-FORMAT.md`: hard to reverse, surprising, a real trade-off. Include the considered options for the main one. If the PRD is in Drive, link it.

## 5. Draft the tasks

Follow steps 1–4 of `${CLAUDE_SKILL_DIR}/tasks.md` to draft the breakdown. For each task with real logic, propose its test seams.

## 6. Independent review

Spawn one fresh general-purpose subagent. It didn't take part, so give it the PRD, the ADRs, the task breakdown with seams, and the repo path. Brief:

> You are a senior engineer reviewing this plan before any code is written. Read the PRD, ADRs, task breakdown and the relevant code. Report only where you disagree or see a real risk: missing requirements, wrong or horizontal slicing, wrong blocking edges, security, data migration, deploy and rollback, running cost, simpler designs. For each: the issue, why it matters, what you'd do. No praise. Under 400 words.

Fix what you agree with. Don't relay it point by point.

## 7. Agree the plan with me

In one message, show:

- the task breakdown (title, blocked by, what it delivers, seams);
- the reviewer's points you **didn't** take or can't settle, each as a question with your recommended answer.

Iterate until I approve.

## 8. Write and commit

- **Branch:** on the base or production branch, `git fetch origin`, then `git switch -c docs/<feature-slug> origin/<base>`. If `/kit-shape` already made one, stay on it.
- Write the task docs with step 5 of `${CLAUDE_SKILL_DIR}/tasks.md`.
- Commit the ADRs and plan: `docs: add <feature> design and plan`.

## 9. Report

1. ADRs written, one line each.
2. Tasks: number, title, blocked by. Say which can run in parallel, and which suit a developer.
3. Anything still open.
4. `Next: /kit-pr to send the plan for review. After you merge it: /kit-build 01.`
