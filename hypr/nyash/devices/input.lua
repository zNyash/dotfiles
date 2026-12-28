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

-- Tablet maps to the main monitor (osu!) so the area is 1:1
hl.device({
  name = "opentabletdriver-virtual-artist-tablet",
  output = "DP-1",
})

-- Ignore the duplicate mouse the kernel makes for the CTL-472, it fights OTD
hl.device({
  name = "wacom-co.-ltd.-ctl-472-mouse",
  enabled = false,
})
