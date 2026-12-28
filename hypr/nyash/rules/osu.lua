-- Only the game (stable or lazer), not other stuff with osu in the name
hl.window_rule({
  name = "osu!",
  match = { class = "(?i)^osu!.*$" },

  immediate = true,
  fullscreen = true,
  workspace = 5,
  opaque = true,
  no_anim = true,
  no_dim = true,
  no_blur = true,
})
