-- osu! Offset Suggester always opens on workspace 10 (the SUPER+0 key).
-- Omarchy's launcher gives its terminal the class below.
hl.window_rule({
  name = "osu-offset-suggester",
  match = { class = "^org\\.omarchy\\.osu-offset-suggester$" },

  workspace = 10,
})
