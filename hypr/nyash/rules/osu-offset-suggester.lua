-- Offset Suggester always opens on workspace 10
hl.window_rule({
  name = "osu-offset-suggester",
  match = { class = "^org\\.omarchy\\.osu-offset-suggester$" },

  workspace = 10,
})
