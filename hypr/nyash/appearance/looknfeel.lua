hl.config({
  general = {
    gaps_in = 4,
    gaps_out = 8,
    border_size = 2,
  },
})

hl.config({
  decoration = {
    rounding = 0, -- square corners, always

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

-- Software cursor, the hardware one is broken on my RX 550 and messed with pen aim
hl.config({
  cursor = {
    no_hardware_cursors = 1,
    warp_on_change_workspace = 0,
  },
})
