Initialize this project for Claude Code development.

Follow these steps in order:

## 1. Serena setup
- Check if `.mcp.json` exists in the project root
  - If not: run `serena-init` via bash, then tell the user to restart Claude Code and re-run `/project-init` — Serena must be running for the next steps
  - If yes: proceed

- Call `check_onboarding_performed`
  - If onboarding has not been done: call `onboarding` now — it will explore the project and write memory files to `.serena/memories/`
  - If already done: read existing memories to orient yourself and summarize what Serena knows

## 2. CLAUDE.md
Check if a `CLAUDE.md` exists in the project root.
- If it exists, read it and confirm it looks complete
- If it does not exist, create one using the project information Serena just gathered (stack, commands, conventions). Use the standard structure: Overview, Stack, Dev Commands, Conventions, Key Context, What NOT to do.

## 3. Commit setup files
If any of the following were created or are untracked, stage and offer to commit them:
- `.mcp.json`
- `.serena/memories/`
- `CLAUDE.md`

Suggest commit message: `chore: add Claude Code project setup`

## 4. Summary
Report what was done and what's ready.
