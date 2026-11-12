-- Tearing / immediate presentation (used by the osu! window rule).
hl.config({
  general = {
    allow_tearing = true,
  },
  -- render = {
  --   direct_scanout = 1,
  -- },

  -- Force zero scaling interferes with fullscreen tearing on XWayland windows:
  -- the window's real size then mismatches the monitor and Hyprland never marks
  -- it as a torn candidate. At 1x scale this changes nothing visually.
  xwayland = {
    force_zero_scaling = false,
  },
})
