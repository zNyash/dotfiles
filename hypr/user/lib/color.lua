-- Small color helpers for Hyprland Lua config.
local M = {}

-- Muted version of a color: same hue, saturation scaled down, fixed lightness.
-- Used for the inactive window border: the primary, darker and desaturated.
M.inactive_saturation = 0.35 -- fraction of the original saturation
M.inactive_lightness = 0.30 -- 0 = black, 1 = white

local function parse(color)
  local hex = color:match("(%x%x%x%x%x%x)")
  return tonumber(hex:sub(1, 2), 16) / 255, tonumber(hex:sub(3, 4), 16) / 255, tonumber(hex:sub(5, 6), 16) / 255
end

-- "rrggbb" (or "#rrggbb" / "rgb(rrggbb)") -> hue 0-360, saturation 0-1, lightness 0-1
function M.hsl(color)
  local r, g, b = parse(color)
  local max, min = math.max(r, g, b), math.min(r, g, b)
  local l, d = (max + min) / 2, max - min
  if d == 0 then
    return 0, 0, l
  end
  local s = d / (1 - math.abs(2 * l - 1))
  local h
  if max == r then
    h = ((g - b) / d) % 6
  elseif max == g then
    h = (b - r) / d + 2
  else
    h = (r - g) / d + 4
  end
  return h * 60, s, l
end

local function from_hsl(h, s, l)
  local c = (1 - math.abs(2 * l - 1)) * s
  local x = c * (1 - math.abs((h / 60) % 2 - 1))
  local m = l - c / 2
  local r, g, b
  if h < 60 then r, g, b = c, x, 0
  elseif h < 120 then r, g, b = x, c, 0
  elseif h < 180 then r, g, b = 0, c, x
  elseif h < 240 then r, g, b = 0, x, c
  elseif h < 300 then r, g, b = x, 0, c
  else r, g, b = c, 0, x end
  local function byte(v) return math.floor((v + m) * 255 + 0.5) end
  return ("rgb(%02x%02x%02x)"):format(byte(r), byte(g), byte(b))
end

function M.muted(color, saturation, lightness)
  local h, s = M.hsl(color)
  return from_hsl(h, s * (saturation or M.inactive_saturation), lightness or M.inactive_lightness)
end

return M
