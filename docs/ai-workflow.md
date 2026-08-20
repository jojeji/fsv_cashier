# AI Workflow

This repo is sometimes changed with AI assistance. To keep those changes understandable and maintainable, use this workflow:

## Before coding

- Start with `grill-with-docs` for larger changes.
- Capture new domain terms in `CONTEXT.md` when a new concept appears.
- Add an ADR in `docs/adr/` when a decision is hard to reverse or surprising later.

## While coding

- Keep changes small and focused.
- Prefer the simplest implementation that solves the problem.
- Avoid leaving temporary code, dead branches, or commented-out experiments behind.

## Before finishing

- Run the relevant checks, usually `flutter analyze` and `flutter test`.
- Do a cleanup pass:
  - remove unused code
  - remove stale imports
  - simplify helpers that are no longer needed
  - update docs if the behavior changed
- If a change affects the glossary, update `CONTEXT.md` immediately.
- If a change affects an architectural choice or workflow, add or update an ADR.

## Good defaults

- Prefer documenting a decision once instead of re-explaining it in chat.
- If a task grows across sessions, use `handoff` so the next session starts with a compact summary.
- When in doubt, leave the codebase clearer than you found it.
