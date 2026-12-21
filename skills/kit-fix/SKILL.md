---
name: kit-fix
description: "Fix one bug: diagnose, agree the root cause, fix, verify, review, report, open the PR. `/kit-fix hotfix <bug>` for production. Use only when the user names kit-fix."
argument-hint: "[hotfix] <bug description, error, or issue link>"
---

# /kit-fix

Fix one bug. My OK on the root cause and fix covers everything up to the open PR, on the conditions in step 6. Never merge.
Stop and ask me the moment a decision is mine. Don't guess.

The bug: $ARGUMENTS

If the first word is `hotfix`, this is a **hotfix**: a production bug that goes straight into the production branch (`main` or `master`).

## 1. Branch

- **Hotfix:** `git fetch origin`, then `git switch -c hotfix/<short-slug> origin/<production>`. Always from the latest production branch, even if you're on another branch. If there are uncommitted changes, stop and ask.
- **Normal fix:** on the base or production branch, `git fetch origin`, then `git switch -c fix/<short-slug> origin/<base>`. On another branch, stay only if it belongs to this bug and its name follows the Git rules. Otherwise, with a clean tree, create the `fix/` branch the same way. Uncommitted changes: ask.
- Record the start point: `git rev-parse HEAD`.

## 2. Diagnose

Use the `diagnosing-bugs` skill. Reproduce locally. Production and staging are read-only: read logs and data with read-only access, and change nothing there.

When you've found the root cause, tell me:

- the root cause, in one or two sentences, with the evidence;
- the fix you propose, what else it touches, and what you rejected;
- how you'll verify it.

Then wait for my OK, even for a one-line fix.

## 3. Fix

- Smallest change that fixes the root cause. No refactors or unrelated cleanup, especially in a hotfix.
- Regression test only where `diagnosing-bugs` finds a correct seam.
- Commit with a `fix:` message that states the root cause, per the Git rules in CLAUDE.md.

## 4. Verify and review

- Verify as in step 4 of `${CLAUDE_SKILL_DIR}/../kit-build/SKILL.md`: the original symptom is gone, and nothing around it broke.
- Review with `${CLAUDE_SKILL_DIR}/../kit-build/review.md`, using the start point as the fixed point and the bug description as the spec.
- Sort the findings as in step 5 of `kit-build`: fix, ask me, or just list.
- Clean up as in step 6 of `kit-build`.

## 5. Report

1. **Bug:** the symptom, root cause and fix. Branch, commits and files touched.
2. **Evidence:** red before the fix, green after.
3. **Ran:** the exact tests, lint and local checks, with results. Then what you couldn't check, and why.
4. **Review:** what you fixed, and the open findings.
5. **Cleaned up:** what you removed, and what's still there.
6. **Draft PR:** title and body, written with `${CLAUDE_SKILL_DIR}/../kit-pr/pr-body.md`.
7. **Hotfix only:** if the repo has another long-lived branch (like `develop`), say it needs this fix too once it's merged.

## 6. Open the PR

Same conditions as step 8 of `kit-build`, where the brief is the fix I approved and the criteria are: the symptom is gone, and nothing around it broke. If they all hold, follow `${CLAUDE_SKILL_DIR}/../kit-pr/SKILL.md` without asking again. Otherwise stop, say which one failed, and end with `Next: "open the PR" or /kit-pr when ready.`
