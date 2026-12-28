-- OBS Studio always goes to workspace 7.
-- Anchored so it doesn't catch Obsidian (md.obsidian.Obsidian).
hl.window_rule({
  name = "obs",
  match = { class = "^(com\\.obsproject\\.Studio|obs)$" },

  workspace = 7,
})
