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

## Windows (WSL2 + WezTerm)

For 1:1 parity with the macOS setup, run everything inside **WSL2** and use **WezTerm** as the terminal.

**1. Install WSL2 + Ubuntu** (PowerShell as admin, one-time):

```powershell
wsl --install -d Ubuntu
```

Reboot if prompted, then finish the Ubuntu user setup when it launches.

**2. Install WezTerm** (PowerShell):

```powershell
winget install wez.wezterm
```

**3. Install MesloLGS NF** on the Windows host — download the four font files from the [Powerlevel10k font page](https://github.com/romkatv/powerlevel10k#meslo-nerd-font-patched-for-powerlevel10k) and double-click each to install.

**4. Install prereqs + Node.js inside Ubuntu**:

```bash
sudo apt update && sudo apt install -y git curl build-essential zsh
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.1/install.sh | bash
source ~/.nvm/nvm.sh
nvm install --lts
```

`nvm` is preferred over `apt install nodejs` — Ubuntu's apt package is usually too old for Claude Code.

**5. Install Claude Code** (still inside Ubuntu):

```bash
npm install -g @anthropic-ai/claude-code
claude --version    # sanity check
```

**6. Bootstrap dotfiles**:

```bash
git clone <this-repo> ~/GitHub/dotfiles
cd ~/GitHub/dotfiles
./install.sh
```

`install.sh` detects WSL and drops `wezterm.lua` at `C:\Users\<you>\.wezterm.lua` automatically, so the host WezTerm picks it up. The config sets `default_domain = 'WSL:Ubuntu'`, so launching WezTerm lands you in zsh with Powerlevel10k — no PowerShell.

**7. Authenticate + finish**: launch WezTerm (you'll land in WSL zsh), then:

```bash
claude              # first run prompts for browser auth
/machine-setup      # inside Claude Code — same as macOS
```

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

### WezTerm (`wezterm/`)
| File | Purpose |
|---|---|
| `wezterm.lua` | Cross-platform WezTerm config — MesloLGS NF font, Tokyo Night theme, defaults to WSL Ubuntu on Windows |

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
