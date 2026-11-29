# Noctalia design system: one set of colors for every app

## Intent

Everything on the desktop should look like one system: GTK apps, Luciole, the
Noctalia shell, the browser (userstyles), editors and terminals. Today they are
close but not the same, because GTK and the browser compute their backgrounds
with our own layer ladder (`bin/layer-ladder`) while Luciole and the shell use
the colors Noctalia generates. Noctalia's generated colors become the single
source; the same kind of area gets the same color in every app.

## Goals

- Every app takes its colors from Noctalia's palette roles (`surface`,
  `surface_container_*`, `primary`, `outline_variant`, ...), whatever palette is
  picked in Noctalia (wallpaper, built-in, community, custom).
- The same UI region uses the same role everywhere, following Luciole (table
  below). A GTK sidebar and Luciole's sidebar are the same hex value.
- Square corners everywhere (radio buttons stay round so they read as radios).
- Hover and selection are neutral (surface shades), not accent-colored.

## Non-goals

- The strict layer-ladder look (crust/layer1..5, "no lines at all"). Divider
  lines are fine.
- Changing Luciole's or Noctalia's own code. Luciole's checked buttons (active
  sidebar row, active tab, view toggle) stay `primary`; that is upstream.
- The Omarchy profile. It keeps the Omarchy theme as today.

## Anti-goals

- Two apps showing different hex values for the same kind of area.
- Any app keeping its own color math (ladders, mixes) for surfaces.
- Rounded corners creeping back in.

## Constraints and facts

- Noctalia emits ~70 roles to templates (`src/theme/tokens.h`). Custom palette
  files only set `surface` and `surface_container`; Noctalia derives the other
  containers (`low` = halfway between surface and surface_container, `high`,
  `highest` above it). So surfaces can't be dictated per container from outside.
- Templates are only rendered for the active mode (`.default.`), plus
  `.dark.`/`.light.` where a template asks for them.
- Luciole's region roles (from its source):
  window/content `surface`, sidebar `surface_container_low`, status bar and
  scroll areas `surface_container`, hover/menus/inputs `surface_container_high`,
  pressed/selected `surface_container_highest` (our Luciole template maps
  `primary_container` there), dividers and dialog outlines `outline_variant`.
- Noctalia's official GTK template (`assets/templates/gtk/gtk{3,4}.css`) maps
  sidebar to `surface_container` and cards/popovers to `surface_container`, so it
  doesn't match Luciole as-is.
- GTK base themes: adw-gtk3-dark (GTK 3) and libadwaita (GTK 4), as today.

## Approaches

- **A. Noctalia's official GTK template unmodified**, plus square-corner CSS.
  Least to maintain, but GTK regions differ from Luciole's (sidebar, cards,
  menus). Rejected: not identical.
- **B. One region-to-role table that every app follows** (picked). GTK gets its
  own Noctalia template, adapted from the official one to the table, plus the
  square-corner/neutral-state rules. The browser userstyles map to the same
  table. Exact match, all colors from Noctalia; we own one GTK template.
- **C. Keep `gtk-layers-build`, swap its inputs for roles.** Same result as B
  with an extra script and a second mapping to keep in sync. Rejected.

## Design

### The table (source of truth)

Written once in `docs/design-system.md` (the user-facing reference) and used by
every app:

| Region | Role | Text on it |
|---|---|---|
| Window, content views, dialogs | `surface` | `on_surface` |
| Sidebar | `surface_container_low` | `on_surface` |
| Header bars, status bars, tab bars, scroll areas, cards | `surface_container` | `on_surface` |
| Hover; menus, popovers, entries, buttons | `surface_container_high` | `on_surface` |
| Selected, pressed | `surface_container_highest` | `on_surface` |
| Secondary text, icons | — | `on_surface_variant` |
| Lines (separators, dividers, outlines) | `outline_variant` | — |
| Accent marks (focus ring, checks, switches, active-tab line, links, primary buttons) | `primary` | `on_primary` |
| Error / warning / success | `error` / `terminal_normal_yellow` / `terminal_normal_green` | `surface` |

Shape: corner radius 0 everywhere except radio buttons; no shadows on header
bars and sidebars; borders only where the base theme draws a separator, in
`outline_variant`.

### GTK

- New template `noctalia/templates/gtk.css` (one file for GTK 3 and 4: named
  colors that adw-gtk3 and libadwaita both read, plus libadwaita's CSS
  variables, plus the shape and neutral-state rules). Rendered by Noctalia to
  `~/.local/state/noctalia/gtk/gtk.css`; `shell-colors.d/60-gtk` links it as
  `~/.config/gtk-{3,4}.0/gtk.css` on the Noctalia profile (same link mechanism as
  now, one target instead of two).
- The widget rules in `gtk-layers-build` (square corners, transparent frames,
  neutral selection, notebook headers, ...) move into the template with
  `{{colors.<role>.default.hex}}` in place of the ladder variables, re-mapped
  through the table.
- `bin/gtk-layers-build` and its test are removed; `noctalia-colors-hook` no
  longer calls it.

### Browser userstyles

- `browser/userstyles/build.ts` maps the Catppuccin names to roles via the table
  instead of the ladder: `base` = surface, `mantle` = surface_container_low,
  `crust` = surface_container_lowest, `surface0/1/2` =
  surface_container/_high/_highest, `overlay0..2` = outline_variant → outline
  → between outline and on_surface_variant, `subtext0/1` = on_surface_variant,
  `text` = on_surface, `mauve` = primary; hue slots as today.
- The Noctalia template `userstyles-palette.json` gains those roles.
- The Omarchy profile input (`colors.toml`) has no container roles; it keeps
  the current derivation (ladder logic inlined into build.ts, Omarchy only).

### Luciole

Template unchanged (already follows the table: neutral hover/selection).

### Other apps

Already templated straight from roles (VS Code, Neovim, kitty, btop, Hyprland).
Each is checked against the table and adjusted only where it contradicts it
(e.g. VS Code sidebar/selection roles).

### Palettes

- `bin/noctalia-palette-sync`, the `wallpaper-layer-a/-b` custom palettes and
  the `wallpaper_changed` hook are removed. Wallpaper colors come from
  Noctalia's own wallpaper source (`source = "wallpaper"`, scheme `m3-content`).
- If the active palette is `custom wallpaper-layer-*` when they're removed,
  switch Noctalia to `source = "wallpaper"` first (the user is on a community
  palette today, so normally nothing to do).
- `bin/layer-ladder` is removed once nothing uses it, except the Omarchy-only
  derivation inlined in `build.ts` (the Omarchy profile is out of scope).
- Tests that cover the removed pieces go with them; `noctalia/tests/check-colors`
  checks the GTK output against the table instead of the ladder.

## Left to the builder

- Exact libadwaita/adw-gtk3 selectors needed for the shape and neutral-state
  rules (carry over from `gtk-layers-build`, drop what only served the ladder).
- How to verify "identical": sample the rendered GTK CSS and Luciole's
  colors.toml for the same roles; a screenshot check of a GTK app next to Luciole.
- Order of removal so nothing breaks mid-way (GTK first, then userstyles, then
  palette-sync and the ladder).

## Calls made without asking

- Neutral hover/selection kept (the user's earlier rule; the Luciole template
  already does it).
- Cards, header bars and tab bars on `surface_container` (Luciole's status-bar
  role) rather than `surface`, so bars read as bars.
- Palette-sync and the ladder are removed rather than kept unused.
- GTK base theme stays adw-gtk3-dark, as Noctalia's theme mode is dark; the
  template follows the active mode's colors either way.
