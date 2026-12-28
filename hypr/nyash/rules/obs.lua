-- OBS goes to workspace 7 (anchored so it doesn't catch Obsidian)
hl.window_rule({
  name = "obs",
  match = { class = "^(com\\.obsproject\\.Studio|obs)$" },

  workspace = 7,
})
