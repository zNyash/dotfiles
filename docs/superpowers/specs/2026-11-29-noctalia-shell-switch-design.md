# Switchable desktop shell: Omarchy shell ⇄ Noctalia

Date: 2026-11-29 · Repo: `~/.config/dotfiles` (branch `noctalia-shell-switch`)

## Intent

Replace the Omarchy shell (Quickshell bar, launcher, notifications, OSD, lock…) with
**Noctalia v5** as the daily shell, while keeping the Omarchy shell one command away.
The main draw of Noctalia is wallpaper-driven colors applied to apps through templates.

Omarchy itself (packages, scripts, Hyprland base config, screenshot tooling) stays.
Only the *shell layer* is swappable.

## Goals

- One switch (`shell-switch noctalia|omarchy`, plus a launcher entry) changes, together:
  which shell starts, which shell-specific keybindings/options load, and who owns app colors.
- Omarchy updates must not break or silently change the setup.
- Hyprland config becomes modular "the Rust way": every folder has an entry file
  (`mod.lua`) that loads its siblings; a parent entry loads child entries.
- A personal keymap that follows one written guideline (below), with Omarchy's default
  bindings turned off entirely.
- On Noctalia, wallpaper colors drive: kitty, Hyprland borders, Helium (browser), btop,
  VS Code, Neovim, GTK apps (incl. Luciole). Layouts/styles unchanged, colors only.

## Non-goals

- Discord theming (official client needs a client mod; may conflict with the bypass
  launcher). Possible later round, likely via Vesktop.
- Editing anything under `/usr/share/omarchy` (package-owned, overwritten on update).
- Re-creating Omarchy menus (theme, capture, toggles, hardware, share, reminders, system),
  panels (audio, bluetooth, network, clipboard, emojis), pomodoro, dock, scratchpad,
  quake console, screen recording, zoom, monitor scaling, keyboard-layout switching,
  universal copy/paste, gaps toggle, calculator. The user doesn't use them.

## Anti-goals (failure even if it "works")

- An Omarchy update revives a removed binding or starts the Omarchy shell alongside Noctalia.
- Switching leaves things half-converted (Noctalia colors in Omarchy mode or vice versa,
  bindings that call a shell that isn't running).
- Losing Omarchy's screenshot behaviour (`omarchy-capture-screenshot` / omasnap). It is
  shell-independent (notifications go through any notification daemon) and must stay.
- Rounded corners. Style is always square.

## Constraints and facts found

- Omarchy starts the shell unconditionally: `default/hypr/autostart.lua` runs
  `omarchy-launch-shell` on `hyprland.start`; there is no opt-out flag.
- Hyprland's PATH puts `~/.local/bin` before `/usr/bin` (where `omarchy-launch-shell` lives).
- `hyprland.lua` already supports `omarchy_default_bindings = false`, which skips all of
  Omarchy's default binding modules (media, clipboard, tiling, utilities, applications, …).
- Volume/brightness keys call `omarchy-audio-output-volume`, which draws its popup via
  `omarchy-osd` (Omarchy shell). Media play/pause/next use shell IPC.
- Noctalia 5.3.0 is in Arch `extra` (`pacman -S noctalia`). Commands: `noctalia msg <cmd>`
  (list with `noctalia msg --help`), e.g. `panel-toggle launcher`, `volume-up`, session lock.
  Config is TOML under `~/.config/noctalia/`. Templates: built-ins are opt-in
  (`enable_builtin_templates`, `builtin_ids`), user templates via `[theme.templates.user.<id>]`.
  List built-ins with `noctalia theme --list-builtins` (name varies by version).
- Current idle settings (`~/.config/omarchy/shell.json`): screensaver 150 s, lock 300 s.
- Current GTK theme: `Colloid-Dark-Catppuccin` in `~/.local/share/themes/`.
- Neovim is LazyVim; colorscheme set to `catppuccin` via the catppuccin plugin in
  `nvim/lua/plugins/gruvbox.lua`.
- `~/.config/hypr` and `~/.config/nvim` are symlinks into this repo.
- Omarchy writes its current theme to `~/.local/state/omarchy/current/theme/`
  (`kitty.conf`, `btop.theme`, `chromium.theme`, `vscode.json`, `neovim.lua`, `hyprland.lua`, …)
  and has setters such as `omarchy-theme-set-browser`, `omarchy-theme-set-vscode`,
  `omarchy-theme-set-gnome`.

## Approaches considered

**Stopping the Omarchy shell from starting**
1. *Chosen:* shadow `omarchy-launch-shell` with `~/.local/bin/omarchy-launch-shell` that
   reads the profile and execs Noctalia or `/usr/bin/omarchy-launch-shell`. Update-safe,
   also catches `omarchy-restart-shell`. If Omarchy renames the command, the fallback is
   simply the Omarchy shell starting (safe failure).
2. Kill the Omarchy shell after start: racy, flashes a second bar. Rejected.
3. Edit Omarchy's autostart: package-owned, overwritten on update. Rejected.

**Omarchy default keybindings**
1. *Chosen (user's pick):* `omarchy_default_bindings = false`; every binding lives in the
   user's files. Updates can't add/move/revive keys; cleanup is automatic.
2. Keep defaults and unbind unwanted ones: unbind list grows, updates can revive keys. Rejected.

## Design

### Profile

A single file holds the active shell: `hypr/user/shell` containing `noctalia` or `omarchy`
(one word, trailing newline ok). Read by Hyprland Lua (to pick binding modules), by the
launch wrapper (to pick the shell), and by `shell-switch`. Default when missing or invalid:
`omarchy`.

### File layout (Rust-style modules)

```
hypr/
├── hyprland.lua            # sets omarchy_default_bindings = false, loads Omarchy base, then user entry
├── bindings.lua            # removed (its alt-tab dofile moves into shells/omarchy)
└── user/
    ├── entry.lua           # loads lib, then system, devices, appearance, bindings, rules, shells
    ├── shell               # "noctalia" | "omarchy"
    ├── lib/                # utils.lua (+ profile reader)
    ├── system/mod.lua      → env.lua, autostart.lua
    ├── devices/mod.lua     → input.lua, monitors.lua
    ├── appearance/mod.lua  → looknfeel.lua (rounding = 0), vrr.lua, (tearing.lua off)
    ├── bindings/mod.lua    → apps.lua, windows.lua, workspaces.lua, capture.lua, display.lua
    ├── rules/mod.lua       → opacity.lua, osu.lua, osu-offset-suggester.lua, cliamp.lua, discord.lua, obs.lua
    └── shells/
        ├── mod.lua         # reads profile, requires shells.<profile>.mod
        ├── omarchy/mod.lua → bindings.lua (launcher, switcher, lock, media/OSD)
        └── noctalia/mod.lua→ bindings.lua (same keys, Noctalia commands), colors.lua (generated)
```

Each `mod.lua` is a plain list of `require`s, like today's `entry.lua` module list.
Commenting out a line disables that module. Exact file split inside `bindings/` is the
builder's call as long as each file has one clear concern.

### Shell launch wrapper

`~/.local/bin/omarchy-launch-shell` (tracked in this repo, symlinked/installed into
`~/.local/bin`):
- profile `omarchy` → `exec /usr/bin/omarchy-launch-shell "$@"`.
- profile `noctalia` → start Noctalia if not already running (idempotent: an Omarchy
  update calling `omarchy-restart-shell` must not create a second Noctalia), logging to the
  journal like Omarchy does (`systemd-cat -t noctalia`).

### `shell-switch` command and launcher entry

`shell-switch <noctalia|omarchy>` (and with no argument: toggle):
1. Write the profile file.
2. Stop the running shell (the other one).
3. `hyprctl reload`, then check `hyprctl configerrors`; abort loudly on errors.
4. Start the new shell via the wrapper.
5. Re-apply colors: on `omarchy`, re-run `omarchy theme set <current theme>`;
   on `noctalia`, ask Noctalia to regenerate templates from the current wallpaper.
6. Notify the result.

A `.desktop` entry ("Switch shell") makes it reachable from both launchers.

### Keybinding guideline

| Layer | Meaning |
|---|---|
| `SUPER` | Do the main thing: core actions, main apps by first letter |
| `SUPER+SHIFT` | Same key, alternate/bigger version |
| `SUPER+ALT` | Window placement and precision |
| `SUPER+CTRL` | System and tools |
| `SUPER+SHIFT+ALT` | Web apps and terminal apps by first letter |

Avoid HJKL for anything except directions. Write this guideline as a comment at the top of
`bindings/mod.lua` so future bindings follow it.

### Keymap

Shared (both profiles):

| Keys | Action |
|---|---|
| `SUPER+RETURN` | Terminal |
| `SUPER+SHIFT+RETURN` | Browser |
| `SUPER+E` / `SUPER+SHIFT+E` | Luciole / Luciole in terminal's cwd |
| `SUPER+C` | Code editor |
| `SUPER+A` | Claude (launch or focus) |
| `SUPER+D` | Discord via bypass / toggle Discord workspace (existing logic) |
| `SUPER+M` / `SUPER+SHIFT+M` | cliamp / cliamp lofi stream |
| `SUPER+SHIFT+ALT+Y/W/T` | YouTube / WhatsApp / Twitch web apps |
| `CTRL+SHIFT+ESCAPE` | btop (replaces Mission Center) |
| `SUPER+W` | Close window |
| `CTRL+ALT+DELETE` | Close all windows |
| `SUPER+T` | Float/tile |
| `SUPER+O` | Pop out (float + pin) |
| `SUPER+P` | Pin (moved from `SUPER+SHIFT+P`) |
| `SUPER+F` | Maximize (fill workspace area) |
| `SUPER+ALT+F` | True fullscreen; window forced opaque while fullscreen, restored after unless the user had toggled it opaque already |
| `SUPER+CTRL+F` | Tiled fullscreen (app fullscreen, window keeps its tile size) |
| `SUPER+HJKL` / arrows | Focus |
| `SUPER+ALT+HJKL` / arrows | Move window |
| `SUPER+SHIFT+HJKL` / arrows | Swap window |
| `SUPER+SHIFT+T` | Toggle split (moved from `SUPER+SHIFT+J`; variant of `SUPER+T`) |
| `SUPER+SHIFT+SLASH` (`?`) | Keybindings help, per profile (moved from `SUPER+SHIFT+K`) |
| `SUPER+MINUS/EQUAL` | Resize split, normal step; `+ALT` fine; `+SHIFT` big |
| `SUPER+drag` / `SUPER+right-drag` | Move / resize |
| `SUPER+1…0` | Workspace |
| `SUPER+ALT+1…0` / `SUPER+SHIFT+ALT+1…0` | Move window to workspace / silently |
| `SUPER+scroll` | Cycle workspaces |
| `SUPER+BACKSPACE` | Toggle transparency, this window |
| `SUPER+SHIFT+BACKSPACE` | Toggle transparency, all windows (flips the forced-opaque rule in `opacity.lua`) |
| `SUPER+SHIFT+S`, `PRINT` | Screenshot (`omarchy-capture-screenshot`) |
| `SUPER+CTRL+C` | Color picker |
| `SUPER+CTRL+O` | OCR from screen region |
| `SUPER+SHIFT+F9/F10/F11` | Refresh rate 60/120/165 Hz (existing) |

Per profile (same keys, different backend):

| Keys | Omarchy | Noctalia |
|---|---|---|
| `SUPER+R` | Omarchy launcher/menu | Noctalia launcher |
| `SUPER+TAB`, `ALT+TAB` (+SHIFT reverse) | `vbrosseau.alttab` plugin | Noctalia window switcher |
| `SUPER+CTRL+L` | Omarchy lock | Noctalia session lock |
| `SUPER+N` | Omarchy notification history | Noctalia control center, notifications tab |
| `SUPER+CTRL+W` | Omarchy background switcher | Noctalia wallpaper panel |
| `SUPER+CTRL+V` | Omarchy clipboard panel | Noctalia clipboard panel |
| Volume up/down/mute, `ALT`+volume fine steps, mic mute | Omarchy scripts + Omarchy OSD | `noctalia msg` volume commands (Noctalia OSD) |
| Play/pause/next/prev | Omarchy shell IPC | Noctalia media command or `playerctl` |

**Resize stepping:** resize the dwindle split ratio (not pixels) so every step is a
multiple of one base step and an exact 50/50 is always reachable. Starting values (to be
tuned with the user): fine 0.05, normal 0.1, big 0.2.

### Appearance

- `rounding = 0` in `appearance/looknfeel.lua` (both profiles; overrides Omarchy's default).
- Border colors: Omarchy profile keeps Omarchy theme's `hyprland.lua` override. Noctalia
  profile loads `shells/noctalia/colors.lua` (generated by a Noctalia template) after it,
  setting active/inactive border colors only.

### Colors on Noctalia (templates)

Prefer a Noctalia built-in template where one exists; otherwise a user template in
`~/.config/noctalia/` (tracked in this repo).

| App | Output | How it's loaded |
|---|---|---|
| kitty | Noctalia kitty theme file | kitty config includes it (built-in template supports this) |
| Hyprland | `hypr/user/shells/noctalia/colors.lua` | loaded by `shells/noctalia/mod.lua`; template post-hook runs `hyprctl reload` |
| Helium | browser theme color | same mechanism as `omarchy-theme-set-browser` (policy) |
| btop | `~/.config/btop/themes/noctalia.theme` | `btop.conf` `color_theme` points to it in Noctalia mode |
| VS Code | color customizations / theme JSON | same mechanism as `omarchy-theme-set-vscode` |
| Neovim | standalone colorscheme `nvim/colors/noctalia.lua` (no theme plugin) | LazyVim picks `noctalia` when the profile is `noctalia`, otherwise current behaviour; running instances re-apply on change |
| GTK 3/4 (Luciole, etc.) | recolored copy of `Colloid-Dark-Catppuccin`, e.g. `Colloid-Dark-Noctalia` | selected via gsettings/`gtk-3.0`/`gtk-4.0` in Noctalia mode; palette only, same shapes |

Switching to Omarchy re-applies the last Omarchy theme, which resets all of the above
(the switch must also point btop/Neovim/GTK selections back).

Guard against cross-talk: an `omarchy theme set` run while on Noctalia (manually or by an
update) must not leave Omarchy colors behind. Use an Omarchy `theme-set` hook
(`~/.config/omarchy/hooks/`) that re-applies Noctalia colors when the profile is `noctalia`.

### Noctalia config

`~/.config/noctalia/` tracked in this repo. Ported settings: idle screensaver 150 s and lock
300 s; enable `polkit_agent`; notifications, wallpaper, clipboard history on. Bar layout:
start from Noctalia defaults; refine with the user later.

### Rollout order

1. Restructure into `mod.lua` folders + profile file + `omarchy_default_bindings = false`
   + own keymap, with profile `omarchy`. Verify nothing regressed (`hyprctl configerrors`
   clean, keymap matches table).
2. Launch wrapper and `shell-switch`, still on Omarchy (switch to omarchy is a no-op round trip).
3. Install Noctalia, its config, Noctalia bindings; switch and test; switch back and test.
4. Templates, one app at a time, verifying switch-back resets each.
5. Remove `.bak` files left from earlier edits; commit in logical steps.

## Decisions made during review (user's answers)

- **Swap vs. J/K:** swap gets all four HJKL keys; toggle split → `SUPER+SHIFT+T`,
  keybindings help → `SUPER+SHIFT+SLASH`.
- **Suspend:** the user never suspends this desktop. Omarchy's suspend/lid-close lock paths
  (`omarchy-system-sleep-lock`, `omarchy-system-lid-close`, which call `omarchy-shell lock`)
  are left alone and not redirected. `SUPER+CTRL+L` and Noctalia's idle lock cover locking.
  Revisit if suspend is ever used.
- **Wallpaper:** in Noctalia mode, Noctalia's wallpaper manager is the only one and colors
  follow it. `shell-switch` carries the current wallpaper across in both directions
  (Omarchy's lives at `~/.local/state/omarchy/current/background`), so switching never
  changes the desktop image. The theme-set guard hook must not let `omarchy theme set`
  change the wallpaper while on Noctalia.

## Decisions made during review (designer's calls, user to check)

- **The keymap table is complete.** Anything not listed is dropped, including
  notification-dismiss keys, dictation, logout/power keys (use the launcher/session menu)
  and Hyprland reload. Two additions:
  - `SUPER+SHIFT+SLASH` keybindings help, per profile. Omarchy: `omarchy-menu-keybindings`.
    Noctalia: a simple searchable list, e.g. `hyprctl binds` with descriptions shown in
    the Noctalia launcher or a floating terminal.
  - The ALT+Tab binding in `tiling.lua` is replaced by the per-profile switcher row.
- **GTK on the Omarchy profile** returns to `Colloid-Dark-Catppuccin` (the user's own
  pick, not something `omarchy theme set` produces).
- **Existing theme-set hooks** (`10-owe-sync`, `omazed`) are gated on the profile and skip
  on Noctalia, so they don't push Omarchy colors. Zed is not in the Noctalia app table.

## Left to the builder

- Exact file split inside `bindings/` and helper naming.
- Exact `noctalia msg` command names (verify against installed 5.3.0 with `--help`).
- How the transparency toggles track per-window state (tags are the likely tool).
- Neovim live reload mechanism.
- Which Colloid build path to use for recoloring (source rebuild vs. CSS color replacement).
