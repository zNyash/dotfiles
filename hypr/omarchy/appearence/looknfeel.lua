hl.config({
  general = {
    gaps_in = 4,
    gaps_out = 8,
    border_size = 2,
    allow_tearing = true,
  },
})

hl.config({
  decoration = {
    -- rounding = 8,

    dim_inactive = true,
    dim_strength = 0.15,

    active_opacity = 1,
    inactive_opacity = 1,

    blur = {
      enabled = true,
      size = 8,
      passes = 2,
      new_optimizations = true,
    },
  },
})

-- Software cursor: hardware cursor planes are broken/blank on this RX 550
-- (POLARIS) under RADV, and used to interfere with pen aiming.
hl.config({
  cursor = {
    no_hardware_cursors = 1,
  },
})

-- Force zero scaling interferes with fullscreen tearing on XWayland windows:
-- the window's real size then mismatches the monitor and Hyprland never marks
-- it as a torn candidate. At 1x scale this changes nothing visually.
hl.config({
  xwayland = {
    force_zero_scaling = false,
  },
})
