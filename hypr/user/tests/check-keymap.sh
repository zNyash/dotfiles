#!/usr/bin/env bash
# Compare the live Hyprland keybindings against the expected keymap.
#
#   check-keymap.sh <omarchy|noctalia>
#
# Expected = keymap.shared.txt + keymap.<profile>.txt (next to this script).
# Line format: MODS|KEY|description
#   MODS  space-separated subset of SUPER SHIFT CTRL ALT (any order), or "-"
#   KEY   compared case-insensitively; "0-9" (single digits) expands to a range.
#         Use key names, not code:N — hyprctl reports keycode binds as keycode 0.
#   ~     prefix = allowed but not required
# Binds inside a submap are ignored (they only exist while that submap is active).
# Prints MISSING:/UNEXPECTED: lines and exits 1 on any difference.
set -euo pipefail

profile=${1:?usage: check-keymap.sh <omarchy|noctalia>}
dir=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
shared="$dir/keymap.shared.txt"
own="$dir/keymap.$profile.txt"
[[ -f $own ]] || { echo "no keymap file for profile '$profile'" >&2; exit 2; }

# Canonical form: "<modmask>|<lowercase key>"
mask_of() {
  local mask=0 m
  for m in $1; do
    case ${m^^} in
      SHIFT) ((mask |= 1)) ;;
      CTRL) ((mask |= 4)) ;;
      ALT) ((mask |= 8)) ;;
      SUPER) ((mask |= 64)) ;;
      -) ;;
      *) echo "unknown modifier '$m'" >&2; exit 2 ;;
    esac
  done
  echo "$mask"
}

required=$(mktemp) allowed=$(mktemp) live=$(mktemp)
trap 'rm -f "$required" "$allowed" "$live"' EXIT

while IFS= read -r line; do
  [[ -z ${line// /} || $line == \#* ]] && continue
  target=$required
  if [[ $line == \~* ]]; then target=$allowed; line=${line#\~}; fi
  IFS='|' read -r mods key _ <<<"$line"
  mask=$(mask_of "$mods")
  key=${key,,}
  if [[ $key =~ ^([0-9])-([0-9])$ ]]; then
    for ((c = BASH_REMATCH[1]; c <= BASH_REMATCH[2]; c++)); do echo "$mask|$c" >>"$target"; done
  else
    echo "$mask|$key" >>"$target"
  fi
done < <(cat "$shared" "$own")

hyprctl binds -j | jq -r '.[]
  | select((.submap // "") == "")
  | "\(.modmask)|\(if .key == "" then "code:\(.keycode)" else (.key | ascii_downcase) end)"' |
  sort -u >"$live"

sort -u -o "$required" "$required"
sort -u "$required" "$allowed" >"$allowed.all"

status=0
while IFS= read -r k; do echo "MISSING: $k"; status=1; done < <(comm -23 "$required" "$live")
while IFS= read -r k; do
  desc=$(hyprctl binds -j | jq -r --arg m "${k%%|*}" --arg key "${k#*|}" \
    '[.[] | select((.submap // "") == "" and (.modmask|tostring) == $m and
      ((if .key == "" then "code:\(.keycode)" else (.key|ascii_downcase) end) == $key)) | .description][0] // ""')
  echo "UNEXPECTED: $k ($desc)"
  status=1
done < <(comm -13 "$allowed.all" "$live")
rm -f "$allowed.all"

((status == 0)) && echo "keymap OK ($profile)"
exit $status
