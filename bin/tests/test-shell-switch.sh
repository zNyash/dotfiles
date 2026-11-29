#!/usr/bin/env bash
# Tests for bin/omarchy-launch-shell and bin/shell-switch with stub commands.
#   bin/tests/test-shell-switch.sh
set -uo pipefail

repo=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
fails=0

setup() {
  tmp=$(mktemp -d)
  mkdir -p "$tmp/stubs"
  log="$tmp/log"
  : >"$log"
  export SHELL_SWITCH_PROFILE_FILE="$tmp/shell"
  export SHELL_SWITCH_REAL_LAUNCHER="$tmp/stubs/real-launcher"
  export STUB_LOG="$log" STUB_DIR="$tmp"
  # Generic stub: log argv.
  export SHELL_SWITCH_STOP_MARKER="$tmp/stopping" SHELL_SWITCH_RELAUNCH_DELAY=0
  for cmd in real-launcher quickshell notify-send shell-switch-colors logger; do
    cat >"$tmp/stubs/$cmd" <<'EOF'
#!/usr/bin/env bash
echo "$(basename "$0") $*" >>"$STUB_LOG"
EOF
    chmod +x "$tmp/stubs/$cmd"
  done
  # systemd-cat: log, then run the wrapped command (after "-t TAG --").
  cat >"$tmp/stubs/systemd-cat" <<'EOF'
#!/usr/bin/env bash
echo "systemd-cat $*" >>"$STUB_LOG"
"${@:4}"
EOF
  # noctalia: exits with the next code from $STUB_DIR/exit-codes (default 0);
  # optionally rewrites the profile first.
  cat >"$tmp/stubs/noctalia" <<'EOF'
#!/usr/bin/env bash
echo "noctalia $*" >>"$STUB_LOG"
[[ "$1 $2" == "msg wallpaper-get" ]] && { echo /walls/current.png; exit 0; }
[[ -e $STUB_DIR/switch-profile-on-exit ]] && echo omarchy >"$SHELL_SWITCH_PROFILE_FILE"
code=0
if [[ -s $STUB_DIR/exit-codes ]]; then code=$(head -1 "$STUB_DIR/exit-codes"); sed -i 1d "$STUB_DIR/exit-codes"; fi
exit "$code"
EOF
  chmod +x "$tmp/stubs/systemd-cat" "$tmp/stubs/noctalia"
  # pgrep: "running" when $STUB_DIR/noctalia-running exists.
  cat >"$tmp/stubs/pgrep" <<'EOF'
#!/usr/bin/env bash
echo "pgrep $*" >>"$STUB_LOG"
[[ -e $STUB_DIR/noctalia-running || -e $STUB_DIR/started ]]
EOF
  # hyprctl: configerrors prints $STUB_DIR/configerrors if present.
  cat >"$tmp/stubs/hyprctl" <<'EOF'
#!/usr/bin/env bash
echo "hyprctl $*" >>"$STUB_LOG"
if [[ $1 == configerrors && -e $STUB_DIR/configerrors ]]; then cat "$STUB_DIR/configerrors"; fi
if [[ $1 == dispatch && $2 == *exec_cmd* && ! -e $STUB_DIR/no-start ]]; then touch "$STUB_DIR/started"; fi
exit 0
EOF
  cat >"$tmp/stubs/pkill" <<'EOF'
#!/usr/bin/env bash
echo "pkill $*" >>"$STUB_LOG"
[[ -e $SHELL_SWITCH_STOP_MARKER ]] && echo "stop-marker-present" >>"$STUB_LOG"
rm -f "$STUB_DIR/noctalia-running"
EOF
  chmod +x "$tmp/stubs/pgrep" "$tmp/stubs/hyprctl" "$tmp/stubs/pkill"
  export PATH="$tmp/stubs:$PATH"
}
teardown() { rm -rf "$tmp"; PATH=${PATH#*stubs:}; }

check() { # name condition-description command...
  local name=$1; shift
  if "$@"; then echo "ok   $name"; else echo "FAIL $name"; echo "---- log:"; cat "$log"; fails=$((fails + 1)); fi
}
logged() { grep -qF -- "$1" "$log"; }
not_logged() { ! grep -qF -- "$1" "$log"; }
profile_is() { [[ $(cat "$SHELL_SWITCH_PROFILE_FILE" 2>/dev/null) == "$1" ]]; }

wrapper="$repo/bin/omarchy-launch-shell"
switch="$repo/bin/shell-switch"

# --- wrapper ---
setup
"$wrapper" --x 2>"$tmp/stderr"
check wrapper_execs_omarchy_by_default logged "real-launcher --x"
check wrapper_quiet_when_profile_missing [ ! -s "$tmp/stderr" ]
check shell_profile_quiet_when_missing [ -z "$(PATH="$repo/bin:$PATH" shell-profile 2>&1 >/dev/null)" ]
teardown

setup
echo kde >"$SHELL_SWITCH_PROFILE_FILE"
"$wrapper"
check wrapper_treats_garbage_as_omarchy logged "real-launcher"
teardown

setup
echo noctalia >"$SHELL_SWITCH_PROFILE_FILE"
"$wrapper"
check wrapper_starts_noctalia logged "systemd-cat -t noctalia -- noctalia"
teardown

setup
echo noctalia >"$SHELL_SWITCH_PROFILE_FILE"
touch "$tmp/noctalia-running"
"$wrapper"
check wrapper_noop_when_noctalia_running not_logged "systemd-cat"
teardown

# --- shell-switch ---
setup
echo omarchy >"$SHELL_SWITCH_PROFILE_FILE"
"$switch" >/dev/null
check switch_toggles_to_noctalia profile_is noctalia
check switch_stops_omarchy_shell logged "quickshell kill -p /usr/share/omarchy/shell --any-display"
check switch_reloads_hyprland logged "hyprctl reload"
check switch_starts_through_wrapper logged 'hyprctl dispatch hl.dsp.exec_cmd("omarchy-launch-shell")'
check switch_applies_colors logged "shell-switch-colors noctalia"
teardown

setup
echo noctalia >"$SHELL_SWITCH_PROFILE_FILE"
"$switch" omarchy >/dev/null
check switch_explicit_target profile_is omarchy
check switch_stops_noctalia logged "pkill -x noctalia"
teardown

setup
echo noctalia >"$SHELL_SWITCH_PROFILE_FILE"
touch "$tmp/noctalia-running"
"$switch" omarchy >/dev/null
check switch_passes_noctalia_wallpaper_to_omarchy logged "shell-switch-colors omarchy --wallpaper /walls/current.png"
teardown

setup
echo omarchy >"$SHELL_SWITCH_PROFILE_FILE"
echo "error in bindings.lua" >"$tmp/configerrors"
"$switch" noctalia >/dev/null 2>&1
rc=$?
check aborts_on_config_errors_exit [ "$rc" -eq 1 ]
check aborts_on_config_errors_restores_profile profile_is omarchy
check aborts_on_config_errors_keeps_shell not_logged "quickshell kill"
check aborts_on_config_errors_no_start not_logged "omarchy-launch-shell"
teardown

setup
echo omarchy >"$SHELL_SWITCH_PROFILE_FILE"
"$switch" kde >/dev/null 2>&1
rc=$?
check rejects_unknown_target_exit [ "$rc" -eq 2 ]
check rejects_unknown_target_profile_unchanged profile_is omarchy
teardown

setup
echo omarchy >"$SHELL_SWITCH_PROFILE_FILE"
touch "$tmp/no-start"
SHELL_SWITCH_START_TIMEOUT=1 "$switch" noctalia >/dev/null 2>&1
rc=$?
check start_failure_exit_code [ "$rc" -eq 3 ]
check start_failure_retries_once [ "$(grep -c 'exec_cmd("omarchy-launch-shell")' "$log")" -eq 2 ]
check start_failure_notifies logged "notify-send -u critical"
teardown

noctalia_starts() { grep -c '^noctalia $' "$log"; }

setup
echo noctalia >"$SHELL_SWITCH_PROFILE_FILE"
printf '1\n0\n' >"$tmp/exit-codes"
"$wrapper"
check wrapper_relaunches_noctalia_after_crash [ "$(noctalia_starts)" -eq 2 ]
teardown

setup
echo noctalia >"$SHELL_SWITCH_PROFILE_FILE"
"$wrapper"
check wrapper_stops_on_clean_exit [ "$(noctalia_starts)" -eq 1 ]
teardown

setup
echo noctalia >"$SHELL_SWITCH_PROFILE_FILE"
printf '1\n' >"$tmp/exit-codes"
touch "$SHELL_SWITCH_STOP_MARKER"
"$wrapper"
check wrapper_no_relaunch_on_deliberate_stop [ "$(noctalia_starts)" -eq 1 ]
teardown

setup
echo noctalia >"$SHELL_SWITCH_PROFILE_FILE"
printf '1\n' >"$tmp/exit-codes"
touch "$tmp/switch-profile-on-exit"
"$wrapper"
check wrapper_no_relaunch_after_profile_change [ "$(noctalia_starts)" -eq 1 ]
teardown

setup
echo noctalia >"$SHELL_SWITCH_PROFILE_FILE"
printf '1\n1\n1\n1\n1\n1\n1\n1\n' >"$tmp/exit-codes"
"$wrapper"
check wrapper_gives_up_after_5_relaunches [ "$(noctalia_starts)" -eq 6 ]
teardown

setup
echo noctalia >"$SHELL_SWITCH_PROFILE_FILE"
touch "$tmp/noctalia-running"
"$switch" omarchy >/dev/null
check switch_marks_noctalia_stop_as_deliberate logged "stop-marker-present"
check switch_clears_stop_marker [ ! -e "$SHELL_SWITCH_STOP_MARKER" ]
teardown

((fails == 0)) && echo "all shell-switch tests passed"
exit $((fails > 0))
