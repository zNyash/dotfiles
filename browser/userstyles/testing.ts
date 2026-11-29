// Test helpers shared by the palette builders' tests (userstyles, Discord).
const here = new URL(".", import.meta.url).pathname;

/** The fixed test palette (noctalia/tests/fixtures/tokens.json), dark mode. */
export const tokens: Record<string, string> =
  JSON.parse(Deno.readTextFileSync(`${here}../../noctalia/tests/fixtures/tokens.json`)).dark;

/** What noctalia/templates/userstyles-palette.json renders for the fixture, as a file path. */
export function renderedPaletteFile(): string {
  const t = tokens;
  const file = Deno.makeTempFileSync({ suffix: ".json" });
  Deno.writeTextFileSync(file, JSON.stringify({
    surface: t.surface, on_surface: t.on_surface, on_surface_variant: t.on_surface_variant, primary: t.primary,
    red: t.terminal_normal_red, bright_red: t.terminal_bright_red, yellow: t.terminal_normal_yellow,
    green: t.terminal_normal_green, cyan: t.terminal_normal_cyan, bright_cyan: t.terminal_bright_cyan,
    blue: t.terminal_normal_blue, bright_blue: t.terminal_bright_blue, magenta: t.terminal_normal_magenta,
    bright_magenta: t.terminal_bright_magenta,
    surface_container_lowest: t.surface_container_lowest, surface_container_low: t.surface_container_low,
    surface_container: t.surface_container, surface_container_high: t.surface_container_high,
    surface_container_highest: t.surface_container_highest, outline_variant: t.outline_variant, outline: t.outline,
  }));
  return file;
}
