# Discord in the shell's colors

[Catppuccin for Discord](https://github.com/catppuccin/discord), compiled with
the active palette (Noctalia, or the Omarchy theme) into a Vencord theme. Same
mapping as the browser userstyles (`browser/userstyles/build.ts`,
`docs/design-system.md`): chat `surface`, channel list `surface_container_low`
(Luciole's sidebar), server list `surface_container_lowest`, accent `primary`.

## Setup (once)

Discord → Settings → Vencord → Themes → enable **Noctalia (Catppuccin)**
(`noctalia.theme.css`). The same file is written to Vesktop's themes folder
when it exists. Vencord reloads it whenever it changes.

## How it runs

`browser/userstyles/rebuild` builds the userstyles and then this theme, so it
follows the same hooks: Noctalia's `userstyles` template (palette changes), the
Omarchy theme-set hook and shell switching. Log:
`~/.local/state/userstyles-build.log`.

By hand:

```bash
deno run -A discord/build.ts update                     # re-fetch the pinned theme source
deno run -A discord/build.ts build --palette ~/.local/state/noctalia/userstyles-palette.json
```

## What the build does

- Fetches catppuccin/discord at a pinned commit plus `@catppuccin/palette` and
  `@catppuccin/highlightjs` at the versions its lockfile uses, into
  `~/.cache/catppuccin-discord`. To follow upstream, change `COMMIT` in
  `build.ts` and run `update`.
- Replaces the Mocha palette (the flavor module and the mocha entry of the map
  highlight.js reads) with the palette, sets the accent (`$brand`, blue upstream)
  to the primary, renames it for Vencord's list, compiles with sass 1.58.0 (the
  version upstream uses) and swaps any stock Mocha hex left in the sources.
- Writes the theme atomically, so Discord never reads half a file.

Only the dark half is themed from the palette; the light half stays Latte.

Test: `deno test -A discord/build_test.ts` (after `update`).

## Sunbird (Discord Phoenix)

`discord/sunbird-theme` writes the same palette as a theme for Sunbird's
**desktop-themes** plugin: `~/.local/share/discord-phoenix/sunbird/themes/noctalia.theme.css`.
Phoenix is native, so only the plugin's eight variables apply (backgrounds,
accent, text, muted text, borders), with the mapping above plus popouts
`surface_container_high` and borders `outline_variant`. `rebuild` runs it right
after the Vencord theme. Select it once: Sunbird → Settings → Plugins → reload,
then desktop-themes → **noctalia**.
