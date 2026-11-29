-- Run: lua hypr/user/tests/test-color.lua   (from the dotfiles repo root)
local color = dofile("hypr/user/lib/color.lua")
local failures = 0
local function check(name, ok, detail)
  if ok then print("ok   " .. name) else failures = failures + 1; print("FAIL " .. name .. " " .. (detail or "")) end
end

-- #cba6f7 (Catppuccin mauve): hue ~267°, saturation ~0.84, lightness ~0.81
local muted = color.muted("rgb(cba6f7)")
local hex = muted:match("^rgb%((%x%x%x%x%x%x)%)$")
check("returns_hyprland_rgb", hex ~= nil, muted)
local h, s, l = color.hsl(hex or "000000")
check("keeps_hue", math.abs(h - 267.4) < 3, ("h=%.1f"):format(h))
check("desaturates", s < 0.32 and s > 0.2, ("s=%.2f"):format(s))
check("darkens", math.abs(l - 0.30) < 0.01, ("l=%.2f"):format(l))
check("accepts_hash_hex", color.muted("#cba6f7") == muted)
check("grey_stays_grey", select(2, color.hsl(color.muted("rgb(808080)"):match("%x%x%x%x%x%x"))) < 0.01)

os.exit(failures == 0 and 0 or 1)
