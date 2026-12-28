-- Omarchy's omarchy-hyprland-titlebars plugin puts a titlebar on every
-- floating window. Turn it off for all windows.
hl.window_rule({
  name = "no-titlebars",
  match = { class = ".*" },

  ["hyprbars:no_bar"] = true,
})
