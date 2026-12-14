---
name: kit-build
description: Build one task end to end: implement, commit locally, verify, review, report.
argument-hint: "<task number, task doc path, or short description>"
disable-model-invocation: true
---

# /kit-build

Build one task, then stop with a report. Never push, open a PR or merge.
Stop and ask me the moment a decision is mine (scope, design, a business rule). Don't guess.

## 1. Load the task

The task is: $ARGUMENTS

- A number like `01`: find `docs/plans/*/01-*.md` in this repo only. If more than one feature matches, ask which. If none, ask.
- A path: read that file.
- A description with no task doc: write its acceptance criteria in one short message and wait for my OK before coding.
- Nothing given: ask.

State the task title and its acceptance criteria. If its "Blocked by" names a task that isn't built yet, stop and say so.

Read the repo's `CLAUDE.md`, `GLOSSARY.md` and the ADRs for the area you'll touch.

## 2. Branch

- On the base or production branch (see the Git rules in CLAUDE.md): `git fetch origin`, then `git switch -c feature/<short-slug> origin/<base>` (or the repo's own prefix). Never commit on the base or production branch.
- Already on another branch (a worktree session, or an earlier task): stay on it.
- Record the start point: `git rev-parse HEAD`. The review diffs against it.

## 3. Implement

- Follow the task doc and the existing architecture. Smallest change that meets the criteria.
- Tests: use the `tdd` skill at the seams the task doc agreed. If it names none and the task has real logic, propose seams and wait for my OK. No tests for code without real logic.
- Run the typecheck, linter and the relevant test files as you go. Run the full test suite once at the end.
- Commit in small logical steps with my git identity. Conventional messages (`feat:`, `fix:`, `refactor:`, `test:`, `docs:`, `chore:`). No attribution.

## 4. Verify

Check every acceptance criterion by running the real thing, locally only:

- **Backend:** start the app and call the endpoints (curl). Check the response and the data it wrote.
- **Web:** start the dev server and check it in the browser pane, or with the repo's Playwright tests if it has them.
- **Mobile:** run it on the iOS simulator. Android only if I ask.
- 1–3 screenshots, only for UI.

Never use staging or production. If it needs a secret or env value that isn't set, stop and ask me to set it.

In a cloud session there is no simulator and often no database: run what you can (tests, lint, build), and mark the criteria you couldn't check as **not verified**, with the reason.

For each criterion, note pass or fail and the evidence (the command and a short output, or the screenshot).

## 5. Review

Follow `${CLAUDE_SKILL_DIR}/review.md`, with the start point from step 2 as the fixed point and the task doc as the spec.

Then, one round:

- **Fix yourself:** hard standard violations, clear bugs, security holes, criteria that failed. Commit the fixes and re-verify what they touch.
- **Ask me:** anything that changes scope, design or a business rule, and judgement calls you'd rather keep.

If the task has a task doc, set its **Status** to `done` and commit that with the work.

## 6. Report

Keep it short:

1. **Task:** title, branch, commits (`git log --oneline <start>..HEAD`).
2. **Criteria:** each one ✅ or ❌, with its evidence.
3. **Review:** what you fixed, then the open findings that need me.
4. **Decisions for me**, if any.
5. `Next: /kit-pr when ready.`
