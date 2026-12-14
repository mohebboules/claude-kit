---
name: kit-fix
description: Fix one bug: diagnose, agree the root cause, fix, verify, review, report. Use `/kit-fix hotfix <bug>` for production.
argument-hint: "[hotfix] <bug description, error, or issue link>"
disable-model-invocation: true
---

# /kit-fix

Fix one bug, then stop with a report. Never push, open a PR or merge.
Stop and ask me the moment a decision is mine. Don't guess.

The bug: $ARGUMENTS

If the first word is `hotfix`, this is a **hotfix**: a production bug that goes straight into the production branch (`main` or `master`).

## 1. Branch

- **Hotfix:** `git fetch origin`, then `git switch -c hotfix/<short-slug> origin/<production>`. Always from the latest production branch, even if you're on another branch. If there are uncommitted changes, stop and ask.
- **Normal fix:** on the base or production branch, `git fetch origin`, then `git switch -c bugfix/<short-slug> origin/<base>` (or the repo's own prefix). On another branch, stay on it.
- Record the start point: `git rev-parse HEAD`.

## 2. Diagnose

Use the `diagnosing-bugs` skill. Reproduce locally. Production and staging are read-only: read logs and data with read-only access, and change nothing there.

When you've found the root cause, tell me:

- the root cause, in one or two sentences, with the evidence;
- the fix you propose, and what else it touches.

Then wait for my OK. If the cause is obvious and the fix is a one-liner, say so and go ahead.

## 3. Fix

- Smallest change that fixes the root cause. No refactors or unrelated cleanup, especially in a hotfix.
- Regression test only where `diagnosing-bugs` finds a correct seam.
- Commit with a `fix:` message that states the root cause. My git identity, no attribution.

## 4. Verify and review

- Verify as in step 4 of `${CLAUDE_SKILL_DIR}/../kit-build/SKILL.md`: the original symptom is gone, and nothing around it broke.
- Review with `${CLAUDE_SKILL_DIR}/../kit-build/review.md`, using the start point as the fixed point and the bug description as the spec.
- Fix obvious findings yourself. Ask me about the rest.

## 5. Report

1. **Bug:** the symptom, root cause and fix. Branch and commits.
2. **Evidence:** red before the fix, green after.
3. **Review:** what you fixed, and the open findings.
4. **Hotfix only:** if the repo has another long-lived branch (like `develop`), say it needs this fix too once it's merged.
5. `Next: /kit-pr when ready.`
