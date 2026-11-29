#!/usr/bin/env bash
# Tests for bin/shell-switch-colors, the theme-set guard hook, and the
# profile gate on other theme-set hooks. Stub commands log their argv.
#   bin/tests/test-shell-switch-colors.sh
set -uo pipefail

repo=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
fails=0

setup() {
  tmp=$(mktemp -d)
  mkdir -p "$tmp/stubs" "$tmp/state" "$tmp/colors.d"
  log="$tmp/log"; : >"$log"
  export STUB_LOG="$log" STUB_DIR="$tmp"
  export SHELL_SWITCH_PROFILE_FILE="$tmp/shell"
  export SHELL_SWITCH_OMARCHY_STATE="$tmp/state"
  export SHELL_SWITCH_COLORS_D="$tmp/colors.d"
  export SHELL_SWITCH_READY_TIMEOUT=1
  printf '#!/usr/bin/env bash\necho "omarchy-theme-set $* wait=${OMARCHY_THEME_WAIT:-} skipbg=${OMARCHY_THEME_SKIP_BACKGROUND:-}" >>"$STUB_LOG"\n' >"$tmp/stubs/omarchy-theme-set"
  for cmd in omarchy-theme-bg-set omarchy-shell shell-switch-colors omazed noctalia-palette-sync; do
    printf '#!/usr/bin/env bash\necho "%s $*" >>"$STUB_LOG"\n' "$cmd" >"$tmp/stubs/$cmd"
  done
  # noctalia: wallpaper-get prints $STUB_DIR/noctalia-wallpaper contents.
  cat >"$tmp/stubs/noctalia" <<'EOF'
#!/usr/bin/env bash
echo "noctalia $*" >>"$STUB_LOG"
[[ "$1 $2" == "msg wallpaper-get" ]] && cat "$STUB_DIR/noctalia-wallpaper" 2>/dev/null
exit 0
EOF
  chmod +x "$tmp"/stubs/*
  export PATH="$tmp/stubs:$PATH"
  touch "$tmp/omarchy-bg.png" "$tmp/noctalia-bg.png"
  ln -s "$tmp/omarchy-bg.png" "$tmp/state/background"
  echo catppuccin >"$tmp/state/theme.name"
}
teardown() { rm -rf "$tmp"; PATH=${PATH#*stubs:}; }

check() {
  local name=$1; shift
  if "$@"; then echo "ok   $name"; else echo "FAIL $name"; echo "---- log:"; cat "$log"; fails=$((fails + 1)); fi
}
logged() { grep -qF -- "$1" "$log"; }
not_logged() { ! grep -qF -- "$1" "$log"; }
logged_before() { # a b: line with a appears before line with b
  local a b
  a=$(grep -nF -- "$1" "$log" | head -1 | cut -d: -f1)
  b=$(grep -nF -- "$2" "$log" | head -1 | cut -d: -f1)
  [[ -n $a && -n $b && $a -lt $b ]]
}

colors="$repo/bin/shell-switch-colors"
guard="$repo/omarchy-hooks/theme-set.d/zz-noctalia-guard"

setup
"$colors" noctalia
check noctalia_takes_omarchy_wallpaper logged "noctalia msg wallpaper-set $tmp/omarchy-bg.png"
check noctalia_no_palette_sync not_logged "noctalia-palette-sync" # Noctalia palettes only
check noctalia_applies_templates logged "noctalia msg templates-apply"
teardown

setup
"$colors" noctalia --keep-wallpaper
check keep_wallpaper_skips_wallpaper_set not_logged "wallpaper-set"
check keep_wallpaper_still_applies_templates logged "noctalia msg templates-apply"
teardown

setup
"$colors" omarchy --wallpaper "$tmp/noctalia-bg.png"
check omarchy_reapplies_current_theme logged "omarchy-theme-set catppuccin"
check omarchy_takes_noctalia_wallpaper logged "omarchy-theme-bg-set $tmp/noctalia-bg.png"
check omarchy_wallpaper_after_theme logged_before "omarchy-theme-set catppuccin" "omarchy-theme-bg-set"
check omarchy_theme_set_waits_for_app_setters logged "wait=1"
check omarchy_theme_set_keeps_background logged "skipbg=1"
teardown

setup
"$colors" omarchy --wallpaper "$tmp/missing.png"
check omarchy_ignores_missing_wallpaper not_logged "omarchy-theme-bg-set"
teardown

setup
printf '#!/usr/bin/env bash\necho "app-script $*" >>"$STUB_LOG"\n' >"$tmp/colors.d/10-app"
chmod +x "$tmp/colors.d/10-app"
"$colors" noctalia --keep-wallpaper
check runs_per_app_scripts_with_profile logged "app-script noctalia"
teardown

setup
"$colors" kde 2>/dev/null
rc=$?
check rejects_unknown_profile [ "$rc" -eq 2 ]
teardown

setup
echo omarchy >"$SHELL_SWITCH_PROFILE_FILE"
PATH="$tmp/stubs:$repo/bin:$PATH" bash "$guard" catppuccin
check guard_noop_on_omarchy not_logged "shell-switch-colors"
teardown

setup
echo noctalia >"$SHELL_SWITCH_PROFILE_FILE"
PATH="$tmp/stubs:$repo/bin:$PATH" bash "$guard" catppuccin
check guard_reapplies_noctalia_keeping_wallpaper logged "shell-switch-colors noctalia --keep-wallpaper"
teardown

# The one-line gate added to Omarchy-only theme-set hooks (owe, omazed).
gate='[[ $(shell-profile 2>/dev/null) == noctalia ]] && exit 0'
gated_hook() { PATH="$repo/bin:$PATH" bash -c "$gate"$'\nomazed set "$1"' _ catppuccin; }

setup
echo noctalia >"$SHELL_SWITCH_PROFILE_FILE"
gated_hook
check gated_hook_skips_on_noctalia not_logged "omazed"
echo omarchy >"$SHELL_SWITCH_PROFILE_FILE"
gated_hook
check gated_hook_runs_on_omarchy logged "omazed set catppuccin"
echo "  noctalia  " >"$SHELL_SWITCH_PROFILE_FILE"
check shell_profile_trims [ "$(PATH="$repo/bin:$PATH" shell-profile)" = noctalia ]
echo kde >"$SHELL_SWITCH_PROFILE_FILE"
check shell_profile_defaults_to_omarchy [ "$(PATH="$repo/bin:$PATH" shell-profile)" = omarchy ]
teardown

((fails == 0)) && echo "all shell-switch-colors tests passed"
exit $((fails > 0))
