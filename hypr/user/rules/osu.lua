-- Only the game itself: osu! stable under Wine ("osu!.exe") or lazer ("osu!").
-- A loose ".*osu.*" also caught terminal tools like the offset suggester,
-- whose launcher class is "org.omarchy.osu-offset-suggester".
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
