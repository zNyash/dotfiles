-- No titlebars on any window (Omarchy's titlebar plugin)
hl.window_rule({
  name = "no-titlebars",
  match = { class = ".*" },

  ["hyprbars:no_bar"] = true,
})
