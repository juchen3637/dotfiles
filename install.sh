#!/usr/bin/env bash
set -e

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_DIR="$HOME/.claude"

# ── Colors ───────────────────────────────────────────────────────────────────
BOLD="\033[1m"
DIM="\033[2m"
GREEN="\033[32m"
YELLOW="\033[33m"
CYAN="\033[36m"
RED="\033[31m"
RESET="\033[0m"

header()  { echo -e "\n${BOLD}${CYAN}▸ $1${RESET}"; }
ok()      { echo -e "  ${GREEN}✓${RESET}  $1"; }
linked()  { echo -e "  ${GREEN}✓${RESET}  ${BOLD}$1${RESET} ${DIM}→ $2${RESET}"; }
skipped() { echo -e "  ${YELLOW}–${RESET}  $1 ${DIM}(skipped)${RESET}"; }
missing() { echo -e "  ${RED}✗${RESET}  ${BOLD}$1${RESET}  ${DIM}$2${RESET}"; }
info()    { echo -e "  ${DIM}$1${RESET}"; }

# ── Symlink helper ────────────────────────────────────────────────────────────
symlink() {
  local src="$1"
  local dst="$2"
  local name
  name="$(basename "$dst")"

  if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
    ok "$name (already linked)"
    return
  fi

  if [ -e "$dst" ]; then
    echo -en "  ${YELLOW}?${RESET}  ${BOLD}$name${RESET} already exists. Overwrite? [y/N] "
    read -r reply
    if [[ ! "$reply" =~ ^[Yy]$ ]]; then
      skipped "$name"
      return
    fi
    rm -rf "$dst"
  fi

  ln -sf "$src" "$dst"
  linked "$name" "$src"
}

# ── Banner ────────────────────────────────────────────────────────────────────
echo -e "\n${BOLD}  dotfiles${RESET}  ${DIM}$DOTFILES${RESET}"
echo -e "  ${DIM}────────────────────────────────${RESET}"

# ── 1. Claude Code config ─────────────────────────────────────────────────────
header "Claude Code"
mkdir -p "$CLAUDE_DIR"
symlink "$DOTFILES/claude/CLAUDE.md"              "$CLAUDE_DIR/CLAUDE.md"
symlink "$DOTFILES/claude/settings.json"          "$CLAUDE_DIR/settings.json"
symlink "$DOTFILES/claude/statusline-command.js"  "$CLAUDE_DIR/statusline-command.js"
symlink "$DOTFILES/claude/rules"                  "$CLAUDE_DIR/rules"

mkdir -p "$CLAUDE_DIR/commands"
for cmd in "$DOTFILES/claude/commands/"*.md; do
  [ -f "$cmd" ] && symlink "$cmd" "$CLAUDE_DIR/commands/$(basename "$cmd")"
done

# ── 2. Shell ──────────────────────────────────────────────────────────────────
header "Shell"
symlink "$DOTFILES/shell/.zshrc"   "$HOME/.zshrc"
symlink "$DOTFILES/shell/.p10k.zsh" "$HOME/.p10k.zsh"

# ── 3. WezTerm ────────────────────────────────────────────────────────────────
header "WezTerm"
mkdir -p "$HOME/.config/wezterm"
symlink "$DOTFILES/wezterm/wezterm.lua" "$HOME/.config/wezterm/wezterm.lua"

# On WSL, also drop a copy on the Windows side so the host WezTerm picks it up.
# Symlinks from WSL → /mnt/c are unreliable, so we copy.
if grep -qi microsoft /proc/version 2>/dev/null; then
  WIN_USER="$(cmd.exe /c 'echo %USERNAME%' 2>/dev/null | tr -d '\r\n')"
  if [ -n "$WIN_USER" ] && [ -d "/mnt/c/Users/$WIN_USER" ]; then
    cp "$DOTFILES/wezterm/wezterm.lua" "/mnt/c/Users/$WIN_USER/.wezterm.lua"
    ok "wezterm.lua copied to C:\\Users\\$WIN_USER\\.wezterm.lua"
  else
    info "WSL detected but could not resolve Windows user — copy wezterm/wezterm.lua to %USERPROFILE%\\.wezterm.lua manually"
  fi
fi

# ── 4. Required tools ─────────────────────────────────────────────────────────
header "Tools"

OS="$(uname -s)"

check_tool() {
  if command -v "$1" &>/dev/null; then
    ok "$1"
  else
    missing "$1" "$2"
  fi
}

check_tool "node"    "https://nodejs.org"
check_tool "claude"  "npm install -g @anthropic-ai/claude-code"
check_tool "uv"      "curl -LsSf https://astral.sh/uv/install.sh | sh"
check_tool "uvx"     "(comes with uv)"
if [ "$OS" = "Darwin" ]; then
  check_tool "pyenv" "brew install pyenv"
  check_tool "gh"    "brew install gh"
else
  check_tool "pyenv" "curl https://pyenv.run | bash"
  check_tool "gh"    "https://github.com/cli/cli/blob/trunk/docs/install_linux.md"
fi

# ── 5. Claude Code plugins ───────────────────────────────────────────────────
header "Claude Code plugins"
if command -v claude &>/dev/null; then
  # Official plugins
  for plugin in commit-commands feature-dev code-review claude-md-management hookify frontend-design; do
    if claude plugin install "$plugin" &>/dev/null 2>&1; then
      ok "$plugin"
    else
      ok "$plugin (already installed)"
    fi
  done

  # Marketplace plugins
  for marketplace in \
    "https://github.com/affaan-m/everything-claude-code everything-claude-code@everything-claude-code" \
    "https://github.com/nextlevelbuilder/ui-ux-pro-max-skill ui-ux-pro-max@ui-ux-pro-max-skill"; do
    set -- $marketplace
    repo_url="$1" plugin_id="$2"
    plugin_name="${plugin_id%%@*}"
    claude plugin marketplace add "$repo_url" &>/dev/null 2>&1 || true
    if claude plugin install "$plugin_id" &>/dev/null 2>&1; then
      ok "$plugin_name"
    else
      ok "$plugin_name (already installed)"
    fi
  done
else
  info "Claude Code not found — skipping plugin install"
fi

# ── 6. Next steps ─────────────────────────────────────────────────────────────
header "Next steps"
info "Restart your terminal, then open Claude Code and run:"
echo -e "\n    ${BOLD}/machine-setup${RESET}    — interactive guided setup\n"

echo -e "${DIM}  For each new project, open Claude Code and run:${RESET}"
info "/project-init     — sets up Serena, onboards codebase, scaffolds CLAUDE.md"
echo ""
