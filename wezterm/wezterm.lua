-- WezTerm config — cross-platform (macOS, Linux, Windows)
-- Install MesloLGS NF for Powerlevel10k icons:
--   https://github.com/romkatv/powerlevel10k#meslo-nerd-font-patched-for-powerlevel10k

local wezterm = require 'wezterm'
local config = wezterm.config_builder and wezterm.config_builder() or {}

-- Font
config.font = wezterm.font 'MesloLGS NF'
config.font_size = 13.0

-- Theme
config.color_scheme = 'Tokyo Night'

-- Window
config.window_decorations = 'RESIZE'
config.window_padding = { left = 8, right = 8, top = 8, bottom = 8 }
config.hide_tab_bar_if_only_one_tab = true
config.use_fancy_tab_bar = false
config.scrollback_lines = 10000

-- On Windows, default to WSL Ubuntu so we land in zsh, not PowerShell
if wezterm.target_triple:find 'windows' then
  config.default_domain = 'WSL:Ubuntu'
end

return config
