#!/usr/bin/env bash
# Hyprland must resolve omarchy-launch-shell to the ~/.local/bin wrapper
# (Omarchy's envs.lua puts /usr/share/omarchy/bin first; system/env.lua fixes it).
first=$(hyprctl eval 'error(os.getenv("PATH"))' 2>&1 | grep -o '/[^:]*' | head -1)
if [[ $first == "$HOME/.local/bin" ]]; then echo "ok   local_bin_first_in_hyprland_path"; exit 0; fi
echo "FAIL local_bin_first_in_hyprland_path: first entry is $first"; exit 1
