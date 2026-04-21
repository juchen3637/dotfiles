# dotfiles

Personal dev environment — Claude Code config, shell, and project templates.

## Bootstrap a new machine

```bash
git clone
cd
./install.sh
```

Then open Claude Code and run `/machine-setup` — it will walk through installing Oh My Zsh, Powerlevel10k, required tools, and auth.

> **Note:** Install [MesloLGS NF](https://github.com/romkatv/powerlevel10k#meslo-nerd-font-patched-for-powerlevel10k) in your terminal emulator for Powerlevel10k icons to render correctly. This is a manual step.

## What's included

### Claude Code (`claude/`)
| File | Purpose |
|---|---|
| `CLAUDE.md` | Global instructions — behavior, code style, git rules, Serena usage |
| `settings.json` | Agent teams, pre-enabled plugins, statusline |
| `statusline-command.js` | Custom statusline: repo, branch, model, context % |
| `commands/machine-setup.md` | `/machine-setup` — guided new machine setup |
| `commands/project-init.md` | `/project-init` — Serena onboarding + CLAUDE.md scaffolding |
| `rules/common/` | 9 rule files — agents, coding style, git, security, testing, etc. |
| `rules/python/` | 5 Python-specific rules |
| `rules/typescript/` | 5 TypeScript-specific rules |

### Shell (`shell/`)
| File | Purpose |
|---|---|
| `.zshrc` | Oh My Zsh + Powerlevel10k, pyenv, `serena-init` alias |
| `.p10k.zsh` | Powerlevel10k theme config |

### Templates (`templates/`)
| File | Purpose |
|---|---|
| `project-CLAUDE.md` | Starting point for per-project CLAUDE.md |
| `project-.mcp.json` | Per-project Serena MCP config |

## Per-project setup

```bash
cd my-project
claude            # open Claude Code
/project-init     # sets up Serena, onboards codebase, scaffolds CLAUDE.md, prompts to commit
```

Commit `.mcp.json`, `.serena/memories/`, and `CLAUDE.md` — they persist across machines.

## Pre-enabled Claude Code plugins

| Plugin | Provides |
|---|---|
| `commit-commands` | `/commit`, `/commit-push-pr` |
| `feature-dev` | Structured explore → architect → implement → review workflow |
| `code-review` | `/code-review` |
| `claude-md-management` | `/revise-claude-md` |
| `hookify` | Configurable safety hooks |
| `frontend-design` | High-quality frontend scaffolding |
| `everything-claude-code` | 48 agents, 183 skills, multi-language rules (marketplace) |
| `ui-ux-pro-max` | UI/UX design intelligence — styles, palettes, fonts (marketplace) |
