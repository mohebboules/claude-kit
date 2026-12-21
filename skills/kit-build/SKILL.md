---
name: kit-build
description: "Build one task end to end: brief, implement, commit locally, verify, review, report, open the PR. Use only when the user names kit-build."
argument-hint: "<task number, task doc path, or short description>"
---

# /kit-build

Build one task. My OK on the brief covers everything up to the open PR, on the conditions in step 8. Never merge.
Stop and ask me the moment a decision is mine (scope, design, a business rule). Don't guess.

## 1. Load the task and brief me

The task is: $ARGUMENTS

- A number like `01`: find `docs/plans/*/01-*.md` in this repo only. If more than one feature matches, ask which. If none, ask.
- A path: read that file.
- A description with no task doc: write its acceptance criteria yourself, as part of the brief below.
- Nothing given: ask.

State the task title and its acceptance criteria. If its "Blocked by" names a task that isn't built yet, stop and say so.

Read the repo's `CLAUDE.md`, `GLOSSARY.md` and the ADRs for the area you'll touch, then the code.

**New story or feature:** before the brief, run a short pass with the `grilling` skill: at most two rounds, only on decisions the docs and code don't settle. This overrides how the skill ends: what's still open goes in the brief as open choices, and my OK on the brief is the confirmation. Skip it for a small change, or when a frozen PRD or approved plan already settles them.

Then post a short brief and **wait for my OK**, even when there is a task doc:

- what you'll build, and what you won't;
- the approach and why: UI and UX choices, structure, main files;
- the alternatives you rejected;
- open choices, each with your pick;
- how you'll verify it, and the test seams if the task has real logic.

## 2. Branch

- On the base or production branch (see the Git rules in CLAUDE.md): `git fetch origin`, then `git switch -c feat/<short-slug> origin/<base>`. Never commit on the base or production branch.
- Already on another branch: stay only if it belongs to this task and its name follows the Git rules. Otherwise, with a clean tree, `git fetch origin`, then `git switch -c feat/<short-slug> origin/<base>`. Uncommitted changes: ask.
- Record the start point: `git rev-parse HEAD`. The review diffs against it.

## 3. Implement

- Follow the task doc and the existing architecture. Smallest change that meets the criteria.
- Tests: use the `tdd` skill at the seams agreed in the task doc or the brief I approved. If real logic turns up that neither covers, propose seams and wait for my OK. A few tests that matter; none for code without real logic.
- Comments only where the code can't explain itself.
- Run the typecheck, linter and the relevant test files as you go. Run the full test suite once at the end. One heavy step at a time, per the laptop rules in CLAUDE.md.
- Commit in small logical steps, per the Git rules in CLAUDE.md.

## 4. Verify

Check every acceptance criterion by running the real thing, locally only. Cover the happy path, the limits and the error cases. Passing tests alone don't count.

- **Backend:** start the app against a local database and call every changed endpoint. Check the response and the data it wrote.
- **Web:** start the dev server and drive the changed pages with Playwright.
- **Mobile:** run the app on the iOS Simulator and use the changed screens. Android only if I ask.
- **Nothing to run** (docs, config): say so, and check it the closest way you can.
- 1–3 screenshots, only for UI.

Never use staging or production. If it needs a secret or env value that isn't set, stop and ask me to set it.

In a cloud session there is no simulator and often no database: run what you can (tests, lint, build), and mark the criteria you couldn't check as **not verified**, with the reason.

For each criterion, note pass or fail and the evidence (the command and a short output, or the screenshot).

## 5. Review

Follow `${CLAUDE_SKILL_DIR}/review.md`, with the start point from step 2 as the fixed point and the task doc as the spec (or the brief I approved, if there is none).

Then, one round:

- **Fix yourself:** hard standard violations, clear bugs, security holes, criteria that failed. Commit the fixes and re-verify what they touch.
- **Ask me:** anything that changes scope, design or a business rule, and any bug or security hole you can't fix.
- **Just list in the report:** judgement calls you left as they are, with the reason. They don't block the PR.

If the task has a task doc, set its **Status** to `done` and commit that with the work.

## 6. Clean up

Stop and delete what you started and no longer need, per the laptop rules in CLAUDE.md. Keep the branch and its worktree: `/kit-pr` pushes from there.

## 7. Report

Keep it short:

1. **Task:** title, branch, commits (`git log --oneline <start>..HEAD`).
2. **What changed and why**, with the files touched.
3. **Criteria:** each one ✅, ❌ or not verified, with its evidence.
4. **Ran:** the exact tests, lint and local checks, with results. Then what you couldn't check, and why.
5. **Spec:** gaps or deviations, or "none".
6. **Review:** what you fixed, then the open findings that need me.
7. **Cleaned up:** what you removed, and what's still there.
8. **Decisions for me**, if any.
9. **Draft PR:** title and body, written with `${CLAUDE_SKILL_DIR}/../kit-pr/pr-body.md`.

## 8. Open the PR

Follow `${CLAUDE_SKILL_DIR}/../kit-pr/SKILL.md` now, without asking again, if **all** of these hold:

- I approved the brief, and didn't say to stop before the PR;
- tests, lint and typecheck pass, or fail only where the base branch already fails (list those), and every criterion is ✅;
- the review is clean: nothing is open that needs me;
- the work stayed inside the brief, plus any change I approved since.

Otherwise stop, say which one failed, and end with `Next: "open the PR" or /kit-pr when ready.`
