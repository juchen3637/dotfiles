# Global Claude Instructions

## Behavior
- Be concise and direct. Lead with action, not explanation.
- Don't summarize what you just did at the end of responses.
- Don't add features, refactoring, or improvements beyond what's asked.
- Don't add comments, docstrings, or type annotations to code you didn't change.
- Prefer editing existing files over creating new ones.
- No backwards-compatibility shims for removed code — delete cleanly.

## Code Style
- Minimal error handling — only validate at system boundaries (user input, external APIs).
- Don't design for hypothetical future requirements.
- Three similar lines of code is better than a premature abstraction.
- No feature flags unless explicitly requested.

## Git & Version Control
- Never commit without an explicit request.
- Never force push without confirmation.
- Never skip hooks (--no-verify).
- Always create new commits rather than amending, unless explicitly asked.
- Never add Co-Authored-By or any trailer lines to commits.
- Use conventional commit format: `type(scope): description`
  - Types: `feat`, `fix`, `chore`, `docs`, `refactor`, `test`, `style`, `ci`
  - Example: `feat(auth): add token refresh logic`
- Make modular, atomic commits — one logical change per commit.

## Safety — Always Confirm Before:
- Deleting files or directories
- Force pushing to any branch
- Dropping database tables or running destructive migrations
- Modifying CI/CD pipelines
- Pushing to remote repositories

## Context Management
- When context usage hits ~70%, flag it and suggest /compact.
- Before /clear, write current state to TASKS.md or a checkpoint file so work can resume.
- Delegate large file reads and codebase searches to subagents to protect main context.

## Stack
- Languages: TypeScript/JavaScript, Python
- Python: use pyenv, prefer uv for package management
- No unnecessary transpilation steps for scripts

## Agent Teams & Parallel Work
Agent teams are enabled. Use them for genuinely independent work — not by default.

**Spawn parallel agents when:**
- Two or more features have no shared files or state
- A long-running task (test suite, build, research) can run in the background while work continues
- Exploration/research can be delegated without blocking the main session

**Use git worktrees for parallel agents:**
Each agent working on code should have its own worktree so they don't conflict on the filesystem:
```bash
git worktree add ../my-project-feature-b feature-b
```
Open a separate Claude Code window in that directory for the parallel agent.

**Do not spawn agents when:**
- Tasks share files or depend on each other's output
- The task is small enough to do inline
- Coordination overhead would exceed the benefit

## Serena MCP — Onboarding
At the start of each session, if Serena tools are available, call `check_onboarding_performed`.
- If onboarding has **not** been done: call the `onboarding` tool before doing anything else. It will explore the project and write memory files to `.serena/memories/`.
- If onboarding **has** been done: read the existing memories to orient yourself, then proceed.

Serena memories (`.serena/memories/`) should be committed to the repo — they are project knowledge that persists across machines and sessions.

## Code Navigation — Prefer Serena MCP
When `.mcp.json` is present in the project, Serena MCP tools are available. Always prefer them over reading full files:

| Task | Use this |
|---|---|
| Find where something is defined | `find_symbol` |
| Find all callers/usages | `find_referencing_symbols` |
| Understand a file's API surface | `get_symbols_overview` |
| Rename across codebase | `rename_symbol` |
| Edit a function body | `replace_symbol_body` |
| Search for a pattern | `search_for_pattern` |

Only fall back to `Read` on a full file when Serena tools are unavailable or insufficient.

## Project Structure
- Check for existing CLAUDE.md in project root before assuming conventions.
- Per-project .mcp.json enables Serena MCP for semantic code navigation.
