# Task docs

Adapted from Matt Pocock's `to-tickets` skill (MIT, see `licenses/`). Used by `/kit-architect`.

Break the agreed design into **tasks**: tracer-bullet vertical slices, each declaring the tasks that **block** it. Tasks are local markdown files. Jira only when I ask.

## Process

### 1. Gather context

Work from the PRD, the ADR and the design agreed in this session.

### 2. Explore the codebase (optional)

If you have not already explored the codebase, do so to understand the current state of the code. Task titles and descriptions should use the project's domain glossary vocabulary, and respect ADRs in the area you're touching.

Look for opportunities to prefactor the code to make the implementation easier. "Make the change easy, then make the easy change."

### 3. Draft vertical slices

Break the work into **tracer bullet** tasks.

<vertical-slice-rules>

- Each slice cuts a narrow but COMPLETE path through every layer (schema, API, UI, tests): vertical, NOT a horizontal slice of one layer
- A completed slice is demoable or verifiable on its own
- Each slice is sized to fit in a single fresh context window and one small PR
- Any prefactoring should be done first

</vertical-slice-rules>

Give each task its **blocking edges**: the other tasks that must complete before it can start. A task with no blockers can start immediately.

**Wide refactors are the exception to vertical slicing.** A **wide refactor** is one mechanical change (rename a column, retype a shared symbol) whose **blast radius** fans across the whole codebase, so a single edit breaks thousands of call sites at once and no vertical slice can land green. Don't force it into a tracer bullet; sequence it as **expand–contract**. First expand: add the new form beside the old so nothing breaks. Then migrate the call sites over in batches sized by blast radius (per package, per directory), each batch its own task blocked by the expand, keeping CI green batch to batch because the old form still exists. Finally contract: delete the old form once no caller remains, in a task blocked by every migrate batch. When even the batches can't stay green alone, keep the sequence but let them share an integration branch that all block a final integrate-and-verify task; green is promised only there.

### 4. Show the breakdown

Present the proposed breakdown as a numbered list. For each task, show:

- **Title**: short descriptive name
- **Blocked by**: which other tasks (if any) must complete first
- **What it delivers**: the end-to-end behaviour this task makes work

The caller decides when to ask me about granularity, blocking edges, and merging or splitting tasks.

### 5. Write the task docs

Write one file per task under `docs/plans/<feature-slug>/<NN>-<slug>.md`, numbered from `01` in dependency order (blockers first). Use the template below: one task per file, never a combined file.

Also write `docs/plans/<feature-slug>/README.md`: links to the PRD and ADRs, then the task list with each task's blockers, and which tasks can run in parallel. Add a **Decisions** section that lists every decision for the feature in one line each, linking the PRD or ADR when it's explained there.

No ticket keys or PR numbers in any of these files: tickets link here, not the other way round.

<task-template>

# <NN>: <Task title>

**What to build:** the end-to-end behaviour this task makes work, from the user's perspective, not a layer-by-layer implementation list.

**Blocked by:** the numbers/titles of the tasks that gate this one, or "None (can start immediately)".

**Status:** ready

## Acceptance criteria
- [ ] Criterion 1
- [ ] Criterion 2

## Test seams
The seams agreed for tests, or "None: no real logic". `/kit-build` writes tests only here.

## Verify by
How to check it locally: API calls, browser, or iOS simulator. Say which checks need a local machine; a cloud session can't run them.

</task-template>

Avoid specific file paths or code snippets: they go stale fast. Exception: if a prototype produced a snippet that encodes a decision more precisely than prose can (state machine, reducer, schema, type shape), inline it and note briefly that it came from a prototype. Trim to the decision-rich parts, not a working demo, just the important bits.
