# Browser userstyles in the shell's colors

The [Catppuccin userstyles](https://userstyles.catppuccin.com) (136 sites, the
list in `styles.txt`), compiled with the active shell's palette and applied by a
small unpacked extension in Helium instead of Stylus. A new wallpaper or theme
re-colors every site; nothing to click or re-import.

```
Noctalia palette ─ template ─► ~/.local/state/noctalia/userstyles-palette.json ─┐
Omarchy theme ─ colors.toml ────────────────────────────────────────────────────┤
                                                                                ▼
                                rebuild ─► build.ts ─► extension/dist/ ─► extension (Helium)
```

## Setup (once)

1. `chrome://extensions` → Developer mode → **Load unpacked** →
   `~/.config/dotfiles/browser/userstyles/extension`.
2. In Stylus, turn off the Catppuccin styles (or Stylus itself) so the two
   don't style the same sites.

## How it runs

- **Noctalia:** the `userstyles` template in `noctalia/config.toml` renders the
  active palette and its post hook runs `rebuild noctalia`.
- **Omarchy:** `omarchy-hooks/theme-set.d/50-userstyles` runs `rebuild omarchy`
  after `omarchy theme set`.
- **Switching profiles:** `bin/shell-colors.d/80-userstyles`.
- `rebuild` runs in the background (one at a time); log in
  `~/.local/state/userstyles-build.log`. The next page load uses the new CSS;
  open tabs switch when focused.

By hand:

```bash
deno run -A build.ts update                 # newer styles from upstream, into ~/.cache/userstyles
./rebuild noctalia                          # or: omarchy, stock
```

## Palette mapping

The palette fills one Catppuccin flavor slot (Mocha for a dark surface, Latte
for a light one) and every style is compiled with both its dark and light
flavor on that slot, so a site looks the same whatever its own theme setting.

| Catppuccin | From (Noctalia role, as in docs/design-system.md) |
|---|---|
| base | surface |
| mantle (sidebars) | surface_container_low |
| crust | surface_container_lowest |
| surface0, surface1, surface2 | surface_container, surface_container_high, surface_container_highest |
| overlay0, overlay1 | outline_variant, outline |
| overlay2, subtext0 | between outline and on_surface_variant |
| subtext1, text | on_surface_variant, on_surface |
| mauve (every style's accent) | primary |
| red, green, yellow, blue, … | the theme's terminal color when it really is that hue (within 40°, not grey); otherwise Catppuccin's, turned up to 15° toward the primary |

On the Omarchy profile the theme's `colors.toml` only has a background, so
the surfaces (mantle … overlay1) are derived from it by lightness steps instead.

Icon `filter:` chains are solved for the new colors, CSS the styles import
(code highlighting themes) is inlined, and stock Catppuccin hex values that
styles hard-code are swapped for the palette's.

## Same behaviour as Stylus

Compiling and applying follow Stylus's own code (`src/js/worker/`,
`src/background/style-manager/matcher.js`, `src/content/style-injector.js`):

- less 4.9.1 with `math: 'parens-division'`, the style's `@var` defaults
  passed as `modifyVars` (select → option value, number/range + units).
- Sections split per `@-moz-document`; `regexp()` strings only get `\\` → `\`.
- `content.js` reads `dist/` with a synchronous XHR at `document_start` (Stylus
  does the same with a prepared blob), so there's no flash of the unstyled page.
- Matching: `domain()` = host or subdomain, `url()` with or without `#fragment`,
  `url-prefix()`, `regexp()` anchored as `^(…)$`.
- The CSS is a constructed stylesheet kept last in `document.adoptedStyleSheets`
  (Stylus's adoptedStyleSheets mode): it beats the page's own CSS like Stylus's
  `<style>` at the end of `<html>` does, and CSP doesn't block it.

Extras on top: page-level (`:root`/`html`) backgrounds are made `!important`
(sites like YouTube force theirs), and `patches/<slug>.less` adds local fixes,
compiled with the palette as `@base`, `@text`, `@accent`, …; `patches/youtube.less`
covers YouTube's obfuscated background variables until
[catppuccin/userstyles#2341](https://github.com/catppuccin/userstyles/pull/2341) is merged.

## Files

- `styles.txt`: styles to build (from the Stylus export of 2026-11-29)
- `build.ts`: `update` fetches; `build` compiles (Deno, npm `less`, `postcss`, `usercss-meta`)
- `patches/`: local fixes per style
- `rebuild`: hook entry point
- `extension/`: the MV3 extension (`content.js` applies, `background.js` forwards
  single-page navigations); `dist/` is generated (git-ignored)

Adding a site: add its slug from the
[styles directory](https://github.com/catppuccin/userstyles/tree/main/styles) to
`styles.txt`, then `update` and `rebuild`.
