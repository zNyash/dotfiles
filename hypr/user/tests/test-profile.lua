-- Run: lua hypr/user/tests/test-profile.lua   (from the dotfiles repo root)
local profile = dofile("hypr/user/lib/profile.lua")

local failures = 0
local function case(name, content, expected)
  local path = os.tmpname()
  if content == nil then
    os.remove(path)
  else
    local f = assert(io.open(path, "w"))
    f:write(content)
    f:close()
  end
  local got = profile.read(path)
  os.remove(path)
  if got == expected then
    print("ok   " .. name)
  else
    failures = failures + 1
    print(("FAIL %s: expected %q, got %q"):format(name, expected, tostring(got)))
  end
end

case("noctalia with newline", "noctalia\n", "noctalia")
case("omarchy with spaces", " omarchy ", "omarchy")
case("empty file", "", "omarchy")
case("unknown word", "kde", "omarchy")
case("missing file", nil, "omarchy")

os.exit(failures == 0 and 0 or 1)
