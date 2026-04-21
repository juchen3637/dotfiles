Guide the user through setting up a new development machine with this dotfiles repo.

Work through each step interactively — check the current state before acting, skip steps that are already done, and confirm before installing anything.

## 1. Dotfiles
- Check if `~/Dev/dotfiles` exists and is a git repo pointing at the correct remote
- If not: instruct user to run `git clone git@github.com:scottie-will/dotfiles.git ~/Dev/dotfiles`
- Run `./install.sh` if symlinks are not already in place

## 2. Shell
- Check if Oh My Zsh is installed (`[ -d ~/.oh-my-zsh ]`)
  - If not: `sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"`
- Check if Powerlevel10k is installed (`[ -d ~/.oh-my-zsh/custom/themes/powerlevel10k ]`)
  - If not: `git clone --depth=1 https://github.com/romkatv/powerlevel10k.git ~/.oh-my-zsh/custom/themes/powerlevel10k`
- Remind the user: install **MesloLGS NF** font in their terminal emulator for p10k icons to render correctly

## 3. Required tools
Check each tool with `command -v`. For any that are missing, install or guide the user:

| Tool | Install command |
|---|---|
| Homebrew | `/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"` |
| `uv` / `uvx` | `curl -LsSf https://astral.sh/uv/install.sh \| sh` |
| pyenv | `brew install pyenv` |
| gh (GitHub CLI) | `brew install gh` |

## 4. Auth
- Check `gh auth status` — if not authenticated, run `gh auth login`

## 5. Python
- Check if pyenv has a recent Python version installed (`pyenv versions`)
- If not, install: `pyenv install 3.12` and `pyenv global 3.12`

## 6. Claude Code plugins
- Plugins are pre-enabled via the symlinked `settings.json`
- To ensure they are installed, run:
  ```
  claude plugin install commit-commands
  claude plugin install feature-dev
  claude plugin install code-review
  claude plugin install claude-md-management
  claude plugin install hookify
  claude plugin install frontend-design
  ```

## 7. Done
Summarize what was installed, what was already present, and any steps that need manual follow-up (e.g. font installation).
