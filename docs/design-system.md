# Design system

One look for the whole desktop on the Noctalia profile. Every app takes its
colors from the palette Noctalia generates (whichever palette is picked in
Noctalia), and the same kind of area gets the same color role everywhere.
Luciole is the reference: the table follows the roles it uses.

## Colors

| Region | Role | Text on it |
|---|---|---|
| Window, content views, dialogs | `surface` | `on_surface` |
| Sidebar | `surface_container_low` | `on_surface` |
| Header bars, status bars, tab bars, scroll areas, cards | `surface_container` | `on_surface` |
| Hover; menus, popovers, entries, buttons | `surface_container_high` | `on_surface` |
| Selected, pressed | `surface_container_highest` | `on_surface` |
| Secondary text, icons, placeholders | | `on_surface_variant` |
| Lines (separators, dividers, outlines, scrollbars) | `outline_variant` (hover `outline`) | |
| Accent marks: focus ring, checks, switches, active-tab line, links, primary buttons | `primary` | `on_primary` |
| Error / warning / success | `error` / `terminal_normal_yellow` / `terminal_normal_green` | `surface` |

Something already on `surface_container_high` (a menu, a popover) steps up to
`surface_container_highest` on hover.

## Shape

- Square corners everywhere; radio buttons stay round so they read as radios.
- Hover and selection are neutral surface shades, never the accent.
- The accent is only for small marks (table above).
- Lines are allowed where the app draws them, in `outline_variant`; no shadows
  on bars and sidebars.

## Where each app's mapping lives

| App | File |
|---|---|
| Noctalia shell | `noctalia/config.toml` and Noctalia's settings (square, borders off) |
| Luciole | `noctalia/templates/luciole-colors.toml` |
| GTK 3 / GTK 4 | `noctalia/templates/gtk3.css`, `noctalia/templates/gtk4.css` |
| Browser (Catppuccin userstyles) | `noctalia/templates/userstyles-palette.json` → `browser/userstyles/build.ts` |
| Discord (Vencord theme) | same palette → `discord/build.ts` (Catppuccin for Discord) |
| VS Code | `noctalia/templates/vscode-theme.json` |
| Neovim | `noctalia/templates/nvim-colors.lua` |
| Terminals, btop, Hyprland borders | Noctalia's built-in / own templates (terminal colors, not regions) |

`noctalia/tests/test-templates.sh` renders the templates from a fixed palette
and checks them against this table.
