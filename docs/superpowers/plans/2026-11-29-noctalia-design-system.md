# Noctalia Design System Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Every app on the Noctalia profile takes its colors from Noctalia's palette roles through one region-to-role table, so the same kind of area has the same hex value in GTK, Luciole, the browser and the editors.

**Architecture:** GTK moves from the `bin/gtk-layers-build` script (layer ladder) to two Noctalia templates rendered to the same output paths. The browser userstyles and the VS Code / Neovim templates are re-mapped to the table. The layer ladder and the wallpaper-palette sync are removed; Noctalia's own palettes are the only source.

**Tech Stack:** Noctalia templates (`{{colors.<role>.default.hex}}`), GTK 3 CSS (adw-gtk3-dark) and GTK 4 CSS (libadwaita), bash tests, Deno (userstyles).

**Spec:** `docs/superpowers/specs/2026-11-29-noctalia-design-system-design.md`

## Global Constraints

- Colors come only from Noctalia roles; no app computes its own surface shades (Omarchy profile excepted).
- The table (spec "The table"): window/content/dialogs `surface`; sidebar `surface_container_low`; header/status/tab bars, cards, scroll areas `surface_container`; hover, menus, popovers, entries, buttons `surface_container_high`; selected/pressed `surface_container_highest`; text `on_surface`, secondary text `on_surface_variant`; lines `outline_variant`; accent marks `primary` / `on_primary`; error/warning/success `error` / `terminal_normal_yellow` / `terminal_normal_green` with `surface` text.
- Corner radius 0 everywhere except radio buttons.
- Hover and selection are neutral (surface shades), never `primary`.
- GTK outputs stay at `~/.local/state/noctalia/gtk/gtk-3.0.css` and `gtk-4.0.css`; `bin/shell-colors.d/60-gtk` keeps linking them.
- Omarchy profile behaviour is unchanged.

## Review Focus

- Noctalia in light mode: templates render `.default.` = light values; the GTK CSS must still come out complete (test renders with `--default-mode light`).
- A template naming a role Noctalia doesn't emit makes Noctalia skip writing the file and GTK silently keeps stale colors (test: render succeeds with the full 74-token fixture).
- GTK 3 only understands `mix()`, GTK 4 only `color-mix()`; a swapped function breaks the whole stylesheet silently (test greps each file for the other's function).
- Switching to the Omarchy profile must still unlink the Noctalia GTK CSS (the 60-gtk tests move into the new test file, not deleted with the old one).
- Running `shell-switch-colors noctalia` after palette-sync is gone must not fail (its test asserts it no longer calls `noctalia-palette-sync`).

---

### Task 1: GTK templates from the table

**Files:**
- Create: `noctalia/templates/gtk4.css`, `noctalia/templates/gtk3.css`
- Create: `noctalia/tests/fixtures/tokens.json` (full token map, both modes)
- Create: `noctalia/tests/test-templates.sh`
- Create: `docs/design-system.md` (the table, user-facing, plus the shape rules)

**Interfaces:**
- Produces: `noctalia/tests/test-templates.sh` with helpers `render <template> [dark|light]` (prints the output path, rendered with `noctalia theme --theme-json fixtures/tokens.json --default-mode <mode> -r in:out`) and `role <name> [dark|light]` (hex from the fixture). Tasks 2 and 4 add checks to this file.

- [ ] **Step 1: Make the fixture.** `noctalia theme ~/Wallpapers/omarchy-catppuccin-1-totoro.webp --both --scheme m3-content -o noctalia/tests/fixtures/tokens.json`. Check: `jq '.dark|keys|length' …` prints `74`.

- [ ] **Step 2: Write the failing tests** in `noctalia/tests/test-templates.sh` (same `check`/`has`/`lacks` style as `bin/tests/test-gtk-layers.sh`):

```bash
g4=$(render gtk4.css dark); g3=$(render gtk3.css dark); g4l=$(render gtk4.css light)
check gtk_renders [ -s "$g4" -a -s "$g3" -a -s "$g4l" ]
for f in "$g4" "$g3"; do
  check "window_surface ${f##*/}"   has "$f" "@define-color window_bg_color $(role surface);"
  check "view_surface ${f##*/}"     has "$f" "@define-color view_bg_color $(role surface);"
  check "sidebar_low ${f##*/}"      has "$f" "@define-color sidebar_bg_color $(role surface_container_low);"
  check "headerbar_container ${f##*/}" has "$f" "@define-color headerbar_bg_color $(role surface_container);"
  check "card_container ${f##*/}"   has "$f" "@define-color card_bg_color $(role surface_container);"
  check "popover_high ${f##*/}"     has "$f" "@define-color popover_bg_color $(role surface_container_high);"
  check "accent_primary ${f##*/}"   has "$f" "@define-color accent_bg_color $(role primary);"
  check "square ${f##*/}"           has "$f" "border-radius: 0"
done
check gtk4_light_window has "$g4l" "@define-color window_bg_color $(role surface light);"
check gtk4_no_gtk3_mix  lacks "$g4" " mix("
check gtk3_no_color_mix lacks "$g3" "color-mix("
check gtk_no_primary_selection lacks "$g4" ":selected { background-color: $(role primary)"
```

- [ ] **Step 3: Run to verify it fails.** `noctalia/tests/test-templates.sh` → FAIL (templates missing; Noctalia prints "failed to render").

- [ ] **Step 4: Write `gtk4.css` and `gtk3.css`.** Start from the `gtk4()` / `gtk3()` heredocs and `named_colors` in `bin/gtk-layers-build`, keeping every selector group and its comment, and replace the shell variables with role tokens:
  - Named colors: window, view, dialog → `surface`; headerbar, card, thumbnail → `surface_container`; sidebar, secondary_sidebar → `surface_container_low`; popover → `surface_container_high`; `headerbar_border_color` and `--border-color` → `outline_variant`; accent/destructive/error/warning/success as the table; keep the transparent shade colors.
  - Widget rules, by function: resting buttons/entries/spinbuttons `surface_container_high`; their hover and pressed/checked `surface_container_highest`; flat buttons transparent → hover `surface_container_high` → pressed `surface_container_highest`; rows hover `surface_container_high`, selected `surface_container_highest` (sidebar rows the same); items inside popovers/menus hover and selected `surface_container_highest`; switch off and check/radio box `surface_container_highest`, on `primary`; scrollbar slider `outline_variant`, hover `outline`; separators, entry hairlines and the Eto `widget` hairline `outline_variant`; frames keep the base theme's border in `outline_variant` (drop the "transparent frame" rule); notebook pages `surface`; text selection `surface_container_highest` with `on_surface`; `.dim-label`/placeholders `on_surface_variant`.
  - Keep: `* { border-radius: 0 }`, round radios, 2px `primary` active-tab line, no notebook header line, splitter rule.
  - Header comment: "Generated by Noctalia from noctalia/templates/gtk4.css; colors follow docs/design-system.md."

- [ ] **Step 5: Write `docs/design-system.md`**: the table, the shape rules (square, round radios, neutral hover/selection, lines in `outline_variant`, accent only for small marks) and one line per app saying where its mapping lives.

- [ ] **Step 6: Run the tests.** `noctalia/tests/test-templates.sh` → all `ok`.

- [ ] **Step 7: Commit** `git add noctalia/templates/gtk3.css noctalia/templates/gtk4.css noctalia/tests docs/design-system.md && git commit -m "gtk: Noctalia templates following the design system table"`

### Task 2: Switch GTK over to the templates

**Files:**
- Modify: `noctalia/config.toml` (add `[theme.templates.user.gtk3]` / `gtk4`)
- Modify: `bin/noctalia-colors-hook:5` (drop `gtk-layers-build`)
- Modify: `noctalia/tests/check-colors.d/50-gtk`
- Move: the 60-gtk tests from `bin/tests/test-gtk-layers.sh` into `noctalia/tests/test-templates.sh`
- Delete: `bin/gtk-layers-build`, `bin/tests/test-gtk-layers.sh`

**Interfaces:**
- Consumes: `noctalia/templates/gtk{3,4}.css` (Task 1).

- [ ] **Step 1: Move the 60-gtk tests.** Copy the `setup`/`teardown` stubs and every check that exercises `bin/shell-colors.d/60-gtk` (links on noctalia, Colloid links and unlink on omarchy, settings.ini rename, gsettings flip) into `test-templates.sh`, with the built files created by `render` into `$GTK_LAYERS_DEST` as `gtk-3.0.css` / `gtk-4.0.css`. Run → all `ok` (60-gtk is unchanged).

- [ ] **Step 2: Update the live check** `check-colors.d/50-gtk`: replace `gtk4_view_is_ladder_layer1` with `gtk4_sidebar_is_container_low` comparing `sidebar_bg_color` to `surface_container_low` read from `~/.config/luciole/colors.toml` `[colors]` (the "identical to Luciole" check), and add the same for `popover_bg_color` vs Luciole's `surface_container_high`. Remove the `layer-ladder` call.

- [ ] **Step 3: Register the templates** in `noctalia/config.toml` next to the other user templates:

```toml
# GTK 3/4: colors from docs/design-system.md, on adw-gtk3-dark / libadwaita.
# 60-gtk links them into ~/.config/gtk-{3,4}.0 and reloads GTK 3 apps.
[theme.templates.user.gtk3]
input_path = "~/.config/noctalia/templates/gtk3.css"
output_path = "~/.local/state/noctalia/gtk/gtk-3.0.css"

[theme.templates.user.gtk4]
input_path = "~/.config/noctalia/templates/gtk4.css"
output_path = "~/.local/state/noctalia/gtk/gtk-4.0.css"
post_hook = "bash ~/.config/dotfiles/bin/shell-colors.d/60-gtk noctalia"
```

- [ ] **Step 4: Drop the builder.** `bin/noctalia-colors-hook` line 5 becomes `"$d/shell-colors.d/60-gtk" noctalia`; delete `bin/gtk-layers-build` and `bin/tests/test-gtk-layers.sh`.

- [ ] **Step 5: Verify live.** `noctalia config validate` → valid; `noctalia msg templates-apply`; `noctalia/tests/check-colors.d/50-gtk` → all `ok`; `noctalia/tests/test-templates.sh` → all `ok`. Open a GTK 4 app (Files or Settings) and GTK 3 app (OpenTabletDriver) and Luciole side by side; sidebar and menus match.

- [ ] **Step 6: Commit** `git add -A noctalia bin && git commit -m "gtk: templates replace gtk-layers-build"`

### Task 3: Browser userstyles from the table

**Files:**
- Modify: `noctalia/templates/userstyles-palette.json` (add roles)
- Modify: `browser/userstyles/build.ts` (`Input`, `noctaliaInput`, `toCatppuccin`; put the lock and command dispatch at the bottom under `if (import.meta.main)` so importing it runs nothing; export `toCatppuccin`, `noctaliaInput`)
- Create: `browser/userstyles/build_test.ts`
- Modify: `browser/userstyles/README.md` (mapping table)

**Interfaces:**
- Produces: `Input` gains optional `roles?: { lowest: string; low: string; container: string; high: string; highest: string; outlineVariant: string; outline: string }`. `toCatppuccin(p: Input): Palette` uses `roles` when present, the inlined ladder otherwise (Omarchy).

- [ ] **Step 1: Write the failing test** `build_test.ts`: build an `Input` from `noctalia/tests/fixtures/tokens.json` `.dark` (via a small helper mirroring the template keys) and assert:

```ts
assertEquals(p.base, t.surface);
assertEquals(p.mantle, t.surface_container_low);
assertEquals(p.crust, t.surface_container_lowest);
assertEquals([p.surface0, p.surface1, p.surface2], [t.surface_container, t.surface_container_high, t.surface_container_highest]);
assertEquals(p.overlay0, t.outline_variant);
assertEquals(p.overlay1, t.outline);
assertEquals(p.subtext1, t.on_surface_variant);
assertEquals(p.text, t.on_surface);
assertEquals(p.mauve, t.primary);
```
plus one Omarchy-shaped input without `roles` still yielding `base === surface` and a `crust` darker than `base`.

- [ ] **Step 2: Run** `deno test -A browser/userstyles/build_test.ts` → FAIL.

- [ ] **Step 3: Implement.** Template keys `surface_container_lowest/_low/_container/_high/_highest`, `outline_variant`, `outline` (Noctalia role names). `noctaliaInput` fills `roles`. Mapping as in the test; `overlay2` = mix(outline, on_surface_variant, 0.5); `subtext0` = mix(outline, on_surface_variant, 0.75); hue slots unchanged.

- [ ] **Step 4: Run** the test → PASS; `./rebuild noctalia` then `tail -1 ~/.local/state/userstyles-build.log` → "built 136 styles (0 failed)".

- [ ] **Step 5: README:** replace the ladder rows of the mapping table with the role rows; note the Omarchy profile keeps its derivation.

- [ ] **Step 6: Commit** `git add browser noctalia/templates/userstyles-palette.json && git commit -m "userstyles: map to the design system table"`

### Task 4: VS Code and Neovim on the table

**Files:**
- Modify: `noctalia/templates/vscode-theme.json`, `noctalia/templates/nvim-colors.lua`
- Modify: `noctalia/tests/test-templates.sh` (checks)

- [ ] **Step 1: Write the failing checks** (render each with the fixture, dark):

```bash
v=$(render vscode-theme.json dark); n=$(render nvim-colors.lua dark)
vs() { jq -r --arg k "$1" '.colors[$k]' "$v"; }
check vscode_sidebar_low      [ "$(vs sideBar.background)" = "$(role surface_container_low)" ]
check vscode_tabbar_container [ "$(vs editorGroupHeader.tabsBackground)" = "$(role surface_container)" ]
check vscode_statusbar_container [ "$(vs statusBar.background)" = "$(role surface_container)" ]
check vscode_list_selection_neutral [ "$(vs list.activeSelectionBackground)" = "$(role surface_container_highest)" ]
check vscode_editor_selection_neutral [ "$(vs editor.selectionBackground)" = "$(role surface_container_highest)" ]
check nvim_float_high  has "$n" "$(role surface_container_high)"
check nvim_no_primary_box lacks "$n" "primary_box"
```

- [ ] **Step 2: Run** → FAIL on the changed keys.

- [ ] **Step 3: Edit the templates.** VS Code: tab strip, inactive tabs, title bar, status bar, activity bar → `surface_container`; list and editor selection → `surface_container_highest` with `on_surface`; leave the rest. Neovim: `NormalFloat`, `Pmenu` → `surface_container_high`; `Visual`, `PmenuSel` → `surface_container_highest` (fg `on_surface`); `StatusLine`/`StatusLineNC` → `surface_container`; drop `primary_box`. kitty, btop and Hyprland stay as they are: they color terminal text and window borders, not UI regions.

- [ ] **Step 4: Run** → all `ok`; `noctalia msg templates-apply`; `noctalia/tests/check-colors.d/40-vscode` → ok.

- [ ] **Step 5: Commit** `git add noctalia && git commit -m "vscode, nvim: follow the design system table"`

### Task 5: Remove the layer ladder and palette sync

**Files:**
- Delete: `bin/noctalia-palette-sync`, `bin/tests/test-noctalia-palette-sync.sh`, `bin/layer-ladder`
- Modify: `noctalia/config.toml` (`[hooks] wallpaper_changed` line and the `[theme]` comment about wallpaper-layer palettes; set `source`/`wallpaper_scheme` comments to Noctalia's own wallpaper source)
- Modify: `bin/shell-switch-colors:43`, `bin/tests/test-shell-switch-colors.sh:20,57`
- Modify: `noctalia/tests/check-colors.sh` (drop the `noctalia-palette-sync;` call), `noctalia/tests/check-colors.d/05-palette` (drop the wallpaper-layer branch)
- Modify: `.gitignore` (drop `noctalia/palettes/`)

- [ ] **Step 1: Guard.** `noctalia msg color-scheme-get`; if it prints `custom wallpaper-layer-*`, run `noctalia msg color-scheme-set wallpaper m3-content` first.

- [ ] **Step 2: Update the test** `test-shell-switch-colors.sh`: replace `noctalia_refreshes_wallpaper_palette` with `noctalia_no_palette_sync` asserting the log does **not** contain `noctalia-palette-sync`; remove it from the stub list. Run → FAIL.

- [ ] **Step 3: Remove** line 43 of `shell-switch-colors`, the files and config lines above; `rm -r ~/.config/noctalia/palettes` (local generated files, git-ignored).

- [ ] **Step 4: Verify.** `grep -rn "layer-ladder\|palette-sync\|wallpaper-layer" --exclude-dir=.git . | grep -v docs/superpowers` → nothing; `bin/tests/test-shell-switch-colors.sh`, `bin/tests/test-shell-switch.sh`, `noctalia/tests/test-templates.sh` → all ok; `noctalia config validate` → valid.

- [ ] **Step 5: Commit** `git add -A && git commit -m "noctalia: drop the layer ladder and palette sync; Noctalia palettes only"`

### Task 6: Whole-system check

- [ ] **Step 1:** `noctalia/tests/check-colors.sh` → "all color checks passed".
- [ ] **Step 2:** Same-role check across apps: for `surface`, `surface_container_low`, `surface_container_high`, compare Luciole `colors.toml`, `gtk-4.0.css`, `~/.local/state/noctalia/userstyles-palette.json` and the VS Code theme → identical hex per role.
- [ ] **Step 3:** Switch palette once in Noctalia (e.g. to a built-in) and repeat Step 2 → still identical; switch back.
- [ ] **Step 4:** Update `docs/design-system.md` if anything changed during the build; push after the user confirms.
