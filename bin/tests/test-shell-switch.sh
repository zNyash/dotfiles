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
  for cmd in real-launcher systemd-cat noctalia quickshell pkill notify-send shell-switch-colors; do
    cat >"$tmp/stubs/$cmd" <<'EOF'
#!/usr/bin/env bash
echo "$(basename "$0") $*" >>"$STUB_LOG"
EOF
    chmod +x "$tmp/stubs/$cmd"
  done
  # pgrep: "running" when $STUB_DIR/noctalia-running exists.
  cat >"$tmp/stubs/pgrep" <<'EOF'
#!/usr/bin/env bash
echo "pgrep $*" >>"$STUB_LOG"
[[ -e $STUB_DIR/noctalia-running ]]
EOF
  # hyprctl: configerrors prints $STUB_DIR/configerrors if present.
  cat >"$tmp/stubs/hyprctl" <<'EOF'
#!/usr/bin/env bash
echo "hyprctl $*" >>"$STUB_LOG"
if [[ $1 == configerrors && -e $STUB_DIR/configerrors ]]; then cat "$STUB_DIR/configerrors"; fi
exit 0
EOF
  chmod +x "$tmp/stubs/pgrep" "$tmp/stubs/hyprctl"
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
"$wrapper" --x
check wrapper_execs_omarchy_by_default logged "real-launcher --x"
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

((fails == 0)) && echo "all shell-switch tests passed"
exit $((fails > 0))
