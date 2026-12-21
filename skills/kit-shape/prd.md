# PRD template

Adapted from Matt Pocock's `to-spec` skill (MIT, see `licenses/`). Shortened: business decisions only. Technical choices, seams and tests belong to `/kit-architect`.

Use the domain words from `GLOSSARY.md`. Keep the whole PRD to about one page. No file paths, no code, no ticket keys or PR numbers.

```markdown
# <Feature name>

**Status:** draft | frozen (<date>)
**Owner:** <name>

## Problem
Who has the problem and what it costs them today. Two or three sentences.

## Goal
What changes for the user when this ships, and how we'll know (one metric or a clear check).

## Solution
What the user can do after this ships, from their side. Short paragraphs or a short list.

## Key user stories
Only the stories that drive a decision or a test. At most 7.
1. As a <actor>, I want <capability>, so that <benefit>.

## Business decisions
Each decision made during grilling, with the reason in one line.
- <decision>: <why>

## Out of scope
What we decided not to do, so nobody builds it by accident.

## Open questions
Anything still undecided, and who decides it.
```
