-- Pull in the wezterm API
local wezterm = require("wezterm")

-- This will hold the configuration.
local config = wezterm.config_builder()
local act = wezterm.action

-- This is where you actually apply your config choices.

-- For example, changing the initial geometry for new windows:
config.initial_cols = 140
config.initial_rows = 32

-- or, changing the font size and color scheme.
config.font = wezterm.font("JetBrainsMono Nerd Font", { weight = "Regular" })
config.font_size = 16
config.color_scheme = "Catppuccin Mocha"

-- macOS: the left Option key sends Alt/Meta (ESC+key) instead of composing
-- accents, so tmux's M-h / M-l bindings and Alt+word jumps work. This is the
-- WezTerm default; it is pinned here so a future default cannot break tmux.
-- The right Option key still composes (Option+n then n -> ñ, Option+3 -> £).
-- On vago both sides of the Option key are plain Alt, from kanata.
config.send_composed_key_when_left_alt_is_pressed = false

-- macOS Command-key shortcuts, matching the vago workflow.
-- On vago the Command position is remapped to Ctrl by kanata before any
-- terminal sees it, so these never fire there: use Konsole's
-- Ctrl+Shift+C/V/T/W (the same "Command+Shift" row) instead.
config.keys = {
  { key = "t", mods = "CMD", action = act.SpawnTab("CurrentPaneDomain") },
  { key = "n", mods = "CMD", action = act.SpawnWindow },
  { key = "w", mods = "CMD", action = act.CloseCurrentTab({ confirm = true }) },
  { key = "c", mods = "CMD", action = act.CopyTo("Clipboard") },
  { key = "v", mods = "CMD", action = act.PasteFrom("Clipboard") },
  { key = "=", mods = "CMD", action = act.IncreaseFontSize },
  { key = "-", mods = "CMD", action = act.DecreaseFontSize },
  { key = "0", mods = "CMD", action = act.ResetFontSize },
  -- Cmd+Left/Right = start/end of line, as in macOS Terminal.
  { key = "LeftArrow", mods = "CMD", action = act.SendKey({ key = "Home" }) },
  { key = "RightArrow", mods = "CMD", action = act.SendKey({ key = "End" }) },
  { key = "[", mods = "CMD|SHIFT", action = act.ActivateTabRelative(-1) },
  { key = "]", mods = "CMD|SHIFT", action = act.ActivateTabRelative(1) },
}

for i = 1, 9 do
  table.insert(config.keys, {
    key = tostring(i),
    mods = "CMD",
    action = act.ActivateTab(i - 1),
  })
end

-- Finally, return the configuration to wezterm:
return config
