#!/usr/bin/env bash
# Live test for bindings/transparency.lua. Opens a throwaway kitty window,
# drives the toggles through `hyprctl eval`, and reads its opacity back.
#   hypr/user/tests/test-transparency.sh
set -uo pipefail

state="${XDG_STATE_HOME:-$HOME/.local/state}/hypr/transparency"
saved_state=$(cat "$state" 2>/dev/null || true)
mod='require("hypr.user.bindings.transparency")'
fails=0

kitty --class transptest -e sleep 60 &
for _ in $(seq 50); do
  addr=$(hyprctl clients -j | jq -r '.[] | select(.class=="transptest") | .address' | head -1)
  [[ -n $addr ]] && break
  sleep 0.1
done
[[ -n ${addr:-} ]] || { echo "FAIL: test window never appeared"; exit 1; }
win="address:$addr"
hyprctl dispatch "hl.dsp.focus({ window = \"$win\" })" >/dev/null

cleanup() {
  hyprctl dispatch "hl.dsp.window.close({ window = \"$win\" })" >/dev/null 2>&1
  if [[ -n $saved_state ]]; then printf '%s\n' "$saved_state" >"$state"; else rm -f "$state"; fi
  hyprctl reload >/dev/null
}
trap cleanup EXIT

opacity() { sleep 0.3; hyprctl getprop "$win" opacity; }
expect() { # name expected
  local got
  got=$(opacity)
  if [[ $got == "$2" ]]; then echo "ok   $1 ($got)"; else echo "FAIL $1: expected $2, got $got"; fails=$((fails + 1)); fi
}
call() { hyprctl eval "$mod.$1()" >/dev/null; }

# Start from the default: every window opaque.
rm -f "$state"; hyprctl reload >/dev/null; sleep 0.5
hyprctl dispatch "hl.dsp.focus({ window = \"$win\" })" >/dev/null

expect "default_opaque" 1
call toggle_window;  expect "window_toggle_makes_transparent" 0.9
hyprctl dispatch 'hl.dsp.window.fullscreen()' >/dev/null
expect "fullscreen_forces_opaque" 1
hyprctl dispatch 'hl.dsp.window.fullscreen()' >/dev/null
expect "leaving_fullscreen_restores_transparency" 0.9
call toggle_window;  expect "window_toggle_back_to_opaque" 1
call toggle_all;     sleep 0.5; expect "global_toggle_makes_transparent" 0.9
call toggle_window;  expect "window_toggle_in_global_mode_makes_opaque" 1
call toggle_window;  expect "window_toggle_in_global_mode_back" 0.9
call toggle_all;     sleep 0.5; expect "global_toggle_back_to_opaque" 1

((fails == 0)) && echo "all transparency tests passed"
exit $((fails > 0))
