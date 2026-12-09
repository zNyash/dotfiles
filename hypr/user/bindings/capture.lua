-- Screenshots and screen tools (shell-independent Omarchy scripts).
o.bind("PRINT", "Screenshot", "omarchy-capture-screenshot")

o.bind("SUPER + CTRL + C", "Color picker", "pkill hyprpicker || hyprpicker -a")
o.bind("SUPER + CTRL + O", "Extract text (OCR)", "omarchy-capture-text")

-- Use ShareX to print screen instead
local sharex = os.getenv("HOME") .. "/AppImages/sharex.appimage"
o.bind("SUPER + SHIFT + S", "Screenshot region (ShareX)", sharex .. " -RectangleRegion")
o.bind("SUPER + SHIFT + CTRL + S", "Screenshot fullscreen (ShareX)", sharex .. " -PrintScreen")
