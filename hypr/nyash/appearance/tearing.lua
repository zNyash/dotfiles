-- Tearing (for osu!)
hl.config({
  general = {
    allow_tearing = true,
  },
  -- render = {
  --   direct_scanout = 1,
  -- },

  -- Force zero scaling breaks tearing on XWayland, and at 1x it changes nothing anyway
  xwayland = {
    force_zero_scaling = false,
  },
})
