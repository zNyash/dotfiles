hl.config({
  input = {
    kb_layout = "us",
    kb_variant = "intl",
    kb_model = "",
    kb_options = "",
    kb_rules = "",

    repeat_delay = 200,
    repeat_rate = 50,

    follow_mouse = 1,

    sensitivity = 0, -- -1.0 - 1.0, 0 means no modification.

    accel_profile = "flat",
  },
})

-- Map OpenTabletDriver artist-mode stylus to the main monitor (osu!) so the
-- tablet area maps 1:1 to the game window.
hl.device({
  name = "opentabletdriver-virtual-artist-tablet",
  output = "DP-1",
})

-- OpenTabletDriver reads the CTL-472 via HIDAPI and does not claim it, so the
-- kernel USB HID driver still exposes a duplicate "mouse" that moves the
-- cursor against OTD (double input = sluggish/erratic pen). Ignore it.
hl.device({
  name = "wacom-co.-ltd.-ctl-472-mouse",
  enabled = false,
})
