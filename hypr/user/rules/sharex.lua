o.window("^sharex$", { float = true })

-- Make the window that opens after a capture float in the bottom-right pined.
o.window({ class = "^sharex$", initial_title = "^Window$" }, {
  float = true,
  pin = true,
  move = { "(monitor_w-window_w-20)", "(monitor_h-window_h-20)" },
})
